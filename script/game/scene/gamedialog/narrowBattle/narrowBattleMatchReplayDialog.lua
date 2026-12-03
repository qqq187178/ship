
-- 狭路相逢 战况回放
narrowBattleMatchReplayDialog=commonDialog:new()

function narrowBattleMatchReplayDialog:new(turn,idx)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.matchTurn = turn -- 比赛的哪一轮
    nc.turnIdx = idx -- 此轮的第几场
    nc.selectLineId = 1 -- 默认显示左路
    nc.playData = nil -- 播放数据
    nc.playTurn  = 0 -- 当前播放到第几回合
    nc.playLineTurnMax = {}-- 每个路线的最大回合数
    nc.playMaxTurn = 1 -- 最大回合数
    nc.playStatus = 0 -- 0:未开始 1:播放中 2:暂停 3:结束中 4:播放结束
    nc.playIdx = 0 -- 本回合播放到哪一步 0=未开始 1=创建船完成 2=船移动完成 3=战斗完成
    nc.playing = false -- 正在执行动画某一步，不接受新的操作，防止多次点击
    nc.shipTb = {{},{}} -- 1=我方 2=敌方
    nc.shipStatus = {{0,0,0},{0,0,0}} -- 双方各个位置的船状态 0=为初始化 1=初始位置 2=战斗位置 3=已死亡
    nc.pauseTick = false
    nc.personVsNumTb = {}
    nc.playSpeed = 1 -- 播放速度

    G_ap("public/narrowBattle/narrowBattleImage2")
    G_ap("public/narrowBattle/narrowBattleImage5")
    G_ap("public/narrowBattle/narrowBattleImage_lineAction3")
    G_ap("public/narrowBattle/narrowBattleImage_replayAction")
    return nc
end

function narrowBattleMatchReplayDialog:dispose()

    base:removeFromNeedRefresh(self)

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

    G_rp("public/narrowBattle/narrowBattleImage2")
    G_rp("public/narrowBattle/narrowBattleImage5")
    G_rp("public/narrowBattle/narrowBattleImage_lineAction3")
    G_rp("public/narrowBattle/narrowBattleImage_replayAction")
    G_rj("public/narrowBattle/narrow_bkg_6.jpg")
end

function narrowBattleMatchReplayDialog:initTableView()
end

function narrowBattleMatchReplayDialog:resetTab()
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

function narrowBattleMatchReplayDialog:initContent()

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

    self:initTopContent()
    self:refreshSchedule()
    self:initFuncBtn()
    self:initLineTab()
    self:initBattleLayer()

    base:addNeedRefresh(self)
end

function narrowBattleMatchReplayDialog:initTopContent()
    if G_isNull(self.contentBg) == true then
        do return end
    end

    local topBgSp = G_addSp(self.contentBg, ccp(G_SW/2,G_SH-85), "narrow_replay_vsBg.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=1})
    G_addSp(topBgSp, ccp(G_getW(topBgSp)/2, G_getH(topBgSp)/2), "narrow_match_vs.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1, scale=0.6})

    local bgWidth, bgHeight = G_getW(topBgSp), G_getH(topBgSp)
    local leftData, rightData = narrowBattleVoApi:getMatchCellData(self.matchTurn,self.turnIdx)
    local leftFlagInfo = G_Json.decode(leftData[7])
    local leftFlagSp = narrowBattleVoApi:addAllianceFlag(topBgSp, leftFlagInfo, 55, 85)
    G_addWrapLb(topBgSp, ccp(110,bgHeight/2+5), "S"..leftData[1], 24, 100, {anchorCcp=ccp(0,0), childNum=1, lbType="left", lbTypeV="bottom"})
    G_addWrapLb(topBgSp, ccp(110,bgHeight/2), leftData[3], G_getLS(22,18), 500, {anchorCcp=ccp(0,1), childNum=1, lbType="left", lbTypeV="top"})

    local rightFlagInfo = G_Json.decode(rightData[7])
    local rightFlagSp = narrowBattleVoApi:addAllianceFlag(topBgSp, rightFlagInfo, bgWidth-55, 85)
    G_addWrapLb(topBgSp, ccp(G_SW-110,bgHeight/2+5), "S"..rightData[1], 24, 100, {anchorCcp=ccp(1,0), childNum=1, lbType="right", lbTypeV="bottom"})
    G_addWrapLb(topBgSp, ccp(G_SW-110,bgHeight/2), rightData[3], G_getLS(22,18), 500, {anchorCcp=ccp(1,1), childNum=1, lbType="right", lbTypeV="top"})
end

function narrowBattleMatchReplayDialog:refreshSchedule(isAction)
    if G_isNull(self.barNode) == true then
        self.barNode=CCNode:create()
        self.barNode:setAnchorPoint(ccp(0,0))
        self.barNode:setPosition(0,0)
        self.bgLayer:addChild(self.barNode, 2)

        -- 播放进度条
        local barBgSp = G_addSp(self.barNode, ccp(G_SW/2, 101), "narrow_replay_barBg2.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1, tag=11})
        local barSp = G_addSp(self.barNode, ccp(G_getPx(barBgSp)-G_getW(barBgSp)/2,G_getPy(barBgSp)), "narrow_replay_bar2.png", {noTouch=true, anchorCcp=ccp(0,0.5), childNum=2, tag=12})
        barSp:setScaleX(0)
    else
        local barSp = tolua.cast(self.barNode:getChildByTag(12), "CCSprite")
        if barSp then
            if isAction then
                barSp:runAction(CCScaleTo:create(5 / self.playSpeed, self.playTurn / self.playMaxTurn, 1))
            else
                barSp:stopAllActions()
                barSp:setScaleX(self.playTurn / self.playMaxTurn)
            end
        end
    end
end

function narrowBattleMatchReplayDialog:initFuncBtn()

    if G_isNull(self.contentBg) == true then
        do return end
    end

    if G_isNull(self.playMenu) == false then
        self.playMenu:removeFromParentAndCleanup(true)
        self.playMenu = nil
    end

    self.funcBtnPosXTb = G_getIconSequencePosx(2, (G_SW-40)/5, G_SW/2, 5)
    self.funcBtnPosXTb[6] = -9999

    local num = 1
    local function clickBtnHandler(tag)
        local time = nil
        if tag == 23 or tag == 25 then
            time = 1000
        end
        if G_checkClickEnable(time)==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if G_isNull(self.playMenu) == true then
            do return end
        end

        if tag == 21 then   -- 重播
            self:replay()
        elseif tag == 22 then   -- 直接从我的战斗播放
            self:gotoMyTurn()
        elseif tag == 23 then  -- 播放
            if self.playStatus == 4 then
                G_showTipsDialog(getlocal("narrowBattle_matchReplayPrompt1"))
                do return end
            end
            self:play()
        elseif tag == 25 then   -- 战报
            self:pause()
            narrowBattleVoApi:showReportDialog(self.layerNum+1,self.matchTurn,self.turnIdx)
        elseif tag == 26 then   -- 暂停
            if self.playStatus == 4 then
                G_showTipsDialog(getlocal("narrowBattle_matchReplayPrompt1"))
                do return end
            end
            self:pause()
        elseif tag == 24 then -- 快进
            self:gotoNextTurn()
        end
    end

    self.playMenu = CCMenu:create()
    self.playMenu:setPosition(0,0)
    self.playMenu:setTouchPriority(-(self.layerNum-1)*20-9)
    self.contentBg:addChild(self.playMenu, 1)

    for i=1, 6, 1 do
        local btnItem = GetButtonItem6("narrow_replay_btn"..i..".png", clickBtnHandler)
        btnItem:setAnchorPoint(ccp(0.5,0.5))
        btnItem:setPosition(self.funcBtnPosXTb[i],49)
        self.playMenu:addChild(btnItem)
        btnItem:setTag(20+i)
        if i == 6 then -- 初始化暂停按钮不可用
            btnItem:setEnabled(false)
            btnItem:setVisible(false)
        end
    end
end

function narrowBattleMatchReplayDialog:initLineTab()
    local tabNum = narrowBattleVoApi:getCfg("branchs")
    self.layerTb = {}
    self.tabItemTb = {}
    local function onClickTab(tag)
        PlayEffect(audioCfg.mouseClick)
        if self.layerTb[tag] == nil then
            local layer = CCLayer:create()
            layer:setContentSize(CCSizeMake(G_SW, G_SH))
            if self.selectLineId == tag then
                layer:setPosition(0,0)
                layer:setVisible(true)
            else
                layer:setPosition(-9999,-9999)
                layer:setVisible(false)
            end
            self.contentBg:addChild(layer)
            self:initTabLayer(layer,tag)
            self.layerTb[tag] = layer
        end
        if self.selectLineId ~= tag then
            for k,v in pairs(self.tabItemTb) do
                local tabBtnLabel=tolua.cast(v:getChildByTag(31),"CCLabelTTF")
                if v:getTag()==tag then
                    v:setEnabled(false)
                    self.selectLineId = tag
                    if tabBtnLabel then
                        tabBtnLabel:setColor(self:getTabLbColor(2))
                    end
                else
                    v:setEnabled(true)
                    if tabBtnLabel then
                        tabBtnLabel:setColor(self:getTabLbColor(1))
                    end
                end
            end
            for k,v in pairs(self.layerTb) do
                if k == tag then
                    self:initTabLayer(v,tag)
                    v:setPosition(0,0)
                    v:setVisible(true)
                else
                    v:setPosition(-9999,-9999)
                    v:setVisible(false)
                end
            end
        end
    end
    local pic1, pic2="narrow_replay_tabBtn1.png", "narrow_replay_tabBtn2.png"
    local posXTb = G_getIconSequencePosx(2,213,G_SW/2,tabNum)
    local tabArray = CCArray:create()
    for k = 1, tabNum, 1 do

        local selectN = CCSprite:createWithSpriteFrameName(pic1)
        local selectS = CCSprite:createWithSpriteFrameName(pic2)
        local selectD = CCSprite:createWithSpriteFrameName(pic2)

        G_addSp(selectN, ccp(27, G_getH(selectN)/2), "narrow_replay_tabFlag"..k.."1.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})
        G_addSp(selectS, ccp(27, G_getH(selectN)/2), "narrow_replay_tabFlag"..k.."2.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})
        G_addSp(selectD, ccp(27, G_getH(selectN)/2), "narrow_replay_tabFlag"..k.."2.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})

        local tabItem = CCMenuItemSprite:create(selectN,selectS,selectD)
        tabItem:registerScriptTapHandler(onClickTab)
        tabItem:setAnchorPoint(ccp(0.5,0.5))
        tabItem:setPosition(posXTb[k],138)
        tabItem:setTag(k)
        tabItem:setEnabled(k~=self.selectLineId)
        tabArray:addObject(tabItem)

        G_addWrapLb(tabItem, ccp(G_getW(tabItem)/2+5,G_getH(tabItem)/2), self:getLinePersonVsNumStr(k), G_getLS(22,18), G_getW(tabItem), {fColor=k==self.selectLineId and self:getTabLbColor(2) or self:getTabLbColor(1), tag = 31, anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

        self.tabItemTb[k] = tabItem
    end
    local tabMenu = CCMenu:createWithArray(tabArray)
    tabMenu:setPosition(ccp(0,0))
    tabMenu:setTouchPriority(-(self.layerNum-1)*20-9)
    self.contentBg:addChild(tabMenu,1)

    onClickTab(self.selectLineId)
end

function narrowBattleMatchReplayDialog:initTabLayer(layer,lineId)

    if G_isNull(layer) == true then
        do return end
    end

    self:initPlayData()

    local tvBgSp = tolua.cast(layer:getChildByTag(101),"CCSprite")
    if tvBgSp == nil then
        tvBgSp = G_addSp(layer, ccp(G_SW/2,165), "narrow_replay_nameBg.png", {noTouch=true, anchorCcp=ccp(0.5,0), childNum=1, tag=101})
        local bgWidth, bgHeight = G_getW(tvBgSp), G_getH(tvBgSp)
        local posY = bgHeight - 6
        for i = 1, 4, 1 do
            local fontSize = i == 1 and G_getLS(22,20) or G_getLS(18,16)
            for n = 1, 2, 1 do
                local posX1 = n == 1 and 10 or bgWidth-10
                local posX2 = n == 1 and 70 or bgWidth-70
                local idxLb = G_addLb(tvBgSp, ccp(posX1,posY), " ", fontSize, {anchorCcp=ccp((n==1 and 0 or 1),1), childNum=1, fColor=i==1 and (n==1 and ccc3(81,240,129) or ccc3(253,80,66)) or G_ColorGray2, isBold=i==1, tag=10*i+(n-1)*2+1})
                G_addLb(tvBgSp, ccp(posX2,G_getPy(idxLb)-G_getH(idxLb)/2), " ", fontSize, {anchorCcp=ccp((n==1 and 0 or 1),0.5), childNum=1, fColor=i==1 and (n==1 and ccc3(81,240,129) or ccc3(253,80,66)) or G_ColorGray2, isBold=n==1, tag=10*i+(n-1)*2+2})
            end
            posY = posY - 34
        end
    end

    for teamId = 1, 2, 1 do
        local userList = self:getTeamNextUserList(teamId, lineId)
        for turn = 1, 4, 1 do
            local idxStr, nameStr = " ", " "
            local userData = userList[turn]
            if userData then
                local turnNumMax = narrowBattleVoApi:getReplayPersonTotalNum(self.matchTurn,self.turnIdx,lineId,teamId)
                idxStr = getlocal("ac_qgjz_lb15",{userData.idx,turnNumMax})
                nameStr = userData.name
            end
            local idxLb = tolua.cast(tvBgSp:getChildByTag(10*turn+(teamId-1)*2+1),"CCLabelTTF")
            if idxLb then
                idxLb:setString(idxStr)
            end
            local nameLb = tolua.cast(tvBgSp:getChildByTag(10*turn+(teamId-1)*2+2),"CCLabelTTF")
            if nameLb then
                nameLb:setString(nameStr)
            end
        end
    end
end

function narrowBattleMatchReplayDialog:initBattleLayer()

    if G_isNull(self.contentBg) == true then
        do return end
    end
    
    if self.battleLayer then
        self.battleLayer:removeFromParentAndCleanup(true)
        self.battleLayer = nil
    end

    self.battleLayer=CCLayer:create()
    self.battleLayer:setContentSize(CCSizeMake(G_SW,G_SH))
    self.battleLayer:setAnchorPoint(ccp(0,0))
    self.battleLayer:setPosition(0,0)
    self.contentBg:addChild(self.battleLayer, 1)

    local linePos = {ccp(268,G_SH-423), ccp(318,G_SH-449), ccp(388,G_SH-475)}
    local bigShipPos = {ccp(82,G_SH-639), ccp(553,G_SH-260)}
    self.shipPos1 = {ccp(65,G_SH-550), ccp(169,G_SH-564), ccp(219,G_SH-640)}
    self.shipPos2 = {ccp(419,G_SH-268), ccp(472,G_SH-327), ccp(573,G_SH-346)}
    self.targetPos1 = {ccp(119,G_SH-383), ccp(306,G_SH-458), ccp(455,G_SH-586)}
    self.targetPos2 = {ccp(190,G_SH-338), ccp(365,G_SH-402), ccp(513,G_SH-533)}

    -- 初始化3条路线
    -- idx: 1=左路 2=中路 3=右路
    local function addOneLine(idx)
        local lineSp = G_addSp(self.battleLayer, linePos[idx], "narrow_line_"..idx.."_1.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1, tag=10+idx})

        if idx == 1 then
            G_addSp(self.battleLayer, bigShipPos[1], "narrow_teamBg11.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=2})
            G_addSp(self.battleLayer, bigShipPos[1], "narrow_team1.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=3})
            G_addSp(self.battleLayer, bigShipPos[2], "narrow_teamBg21.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=2})
            G_addSp(self.battleLayer, bigShipPos[2], "narrow_team2.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=3})
        end
    end
    for i = 1, 3, 1 do
        addOneLine(i)
    end
end

-- 创建新船，如果已经创建过，则将旧船重置为新船的状态
-- teamId: 1=左方 2=右方
-- inTargetPos: 是否直接在战斗位置创建
function narrowBattleMatchReplayDialog:createShip(teamId,lineId,userData,callBack,inTargetPos)

    -- 一个玩家最多战斗几次
    local fireNum = narrowBattleVoApi:getCfg("fightTimes")
    if self:getShipNode(teamId,lineId) == nil then

        local node = CCNode:create()
        node:setPosition(inTargetPos == true and self["targetPos"..teamId][lineId] or self["shipPos"..teamId][lineId])
        self.battleLayer:addChild(node,5)
        self:setShipNode(teamId,lineId,node)

        -- 船底座  圆圈动画
        local bgEffSp = G_addOneEff(node, ccp(0,0), 10, "narrow_teamBgLight"..teamId.."_", {delay = 0.1 / self.playSpeed, anchorCcp=ccp(0.5, 0.5), isblend=true, childNum=1, blendInfo={GL_SRC_ALPHA,GL_ONE}, tag=11})

        -- 船
        local shipSp = G_addSp(node, ccp(0,0), "narrow_team"..teamId..".png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=2, scale=0.55, tag=12})
        shipSp:setOpacity(inTargetPos==true and 255 or 0)

        local infoNode = CCNode:create()
        infoNode:setTag(10)
        infoNode:setScale(inTargetPos==true and 1 or 0.1)
        node:addChild(infoNode,1)

        -- 血量进度条
        local hpBarBgSp = G_addSp(infoNode, ccp(-10,45*math.pow(-1,teamId)), "narrow_replay_barBg1.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1, tag=15})
        local hpBarSp = G_addSp(infoNode, ccp(G_getPx(hpBarBgSp)-G_getW(hpBarBgSp)/2,G_getPy(hpBarBgSp)), "narrow_replay_bar1.png", {noTouch=true, anchorCcp=ccp(0,0.5), childNum=2, tag=13})
        if inTargetPos == true then
            hpBarSp:setScaleX(userData.hp)
        end

        -- 玩家名字
        G_addWrapLb(infoNode, ccp(0,60*math.pow(-1,teamId)), userData.name, G_getLS(22,18), 200, {anchorCcp=ccp(0.5,2-teamId), childNum=2, lbType="center", lbTypeV=teamId == 1 and "top" or "bottom", isBold=true, tag=14})

        local leftNum = narrowBattleVoApi:getCfg("fightTimes") - (inTargetPos == true  and userData.fire or userData.lastFire)
        -- 玩家战斗次数,开火一次灭一个
        for i=1, fireNum, 1 do
            G_addSp(infoNode, ccp(30+20*(i-1),G_getPy(hpBarBgSp)), "narrow_replay_mp"..(leftNum>=i and 2 or 1)..".png", {noTouch=true, anchorCcp=ccp(0,0.5), childNum=2, tag=20+i})
        end

        self:setShipStatus(teamId,lineId,inTargetPos==true and 2 or 1)
    else
        local node = self:getShipNode(teamId,lineId)
        if node then
            -- 船已阵亡，重置为初始状态
            if self:getShipStatus(teamId,lineId) == 3 then

                node:setPosition(self["shipPos"..teamId][lineId])
                node:setVisible(true)

                local bgEffSp = tolua.cast(node:getChildByTag(11), "CCSprite")
                if bgEffSp then
                    bgEffSp:setVisible(true)
                    bgEffSp:setOpacity(255)
                end

                local infoNode = tolua.cast(node:getChildByTag(10), "CCNode")
                if infoNode then
                    infoNode:setScale(0.1)
                end

                self:setShipStatus(teamId,lineId,1)
            end

            local infoNode = tolua.cast(node:getChildByTag(10), "CCNode")
            if infoNode then

                local hpBarBgSp = tolua.cast(infoNode:getChildByTag(15), "CCSprite")
                if hpBarBgSp then
                    hpBarBgSp:setOpacity(255)
                end

                -- 更新血量
                local hpBarSp = tolua.cast(infoNode:getChildByTag(13), "CCSprite")
                if hpBarSp then
                    hpBarSp:setOpacity(255)
                    hpBarSp:setScaleX(userData.lastHp)
                end

                -- 更新玩家名
                local nameLb = tolua.cast(infoNode:getChildByTag(14), "CCLabelTTF")
                if nameLb then
                    nameLb:setOpacity(255)
                    nameLb:setString(userData.name)
                end

                local leftNum = narrowBattleVoApi:getCfg("fightTimes") - (inTargetPos == true  and userData.fire or userData.lastFire)
                -- 更新玩家剩余战斗次数
                for i=1, fireNum, 1 do
                    local pointSp = tolua.cast(infoNode:getChildByTag(20+i), "CCSprite")
                    if pointSp then
                        pointSp:setOpacity(255)
                        pointSp:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("narrow_replay_mp"..(leftNum>=i and 2 or 1)..".png"))
                    end
                end
            end
        end
    end

    local node = self:getShipNode(teamId,lineId)
    if node then
        local function acCallBack()
            if callBack then
                callBack()
            end
        end
        local cb = CCCallFunc:create(acCallBack)
        -- 如果在初始位置，则显示出现动画
        if self:getShipStatus(teamId,lineId) == 1 then
            -- 播放出现动画
            G_addOneEff(node, ccp(0,0), 10, "narrow_showEff"..teamId.."_", {delay = 0.1 / self.playSpeed, anchorCcp=ccp(0.5, 0.5), isblend=true, childNum=2, blendInfo={GL_SRC_ALPHA,GL_ONE}, isOne=true})
            local shipSp = tolua.cast(node:getChildByTag(12), "CCSprite")
            if shipSp then
                shipSp:setOpacity(0)
                shipSp:runAction(CCSequence:createWithTwoActions(CCFadeIn:create(1 / self.playSpeed), cb))
            end
        else
            -- 在战斗位置，则不需要动画
            node:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(1 / self.playSpeed), cb))
        end
    end
end

-- 船移动到战斗位置
function narrowBattleMatchReplayDialog:shipMoveToFightPos(teamId,lineId,callBack)
    local node = self:getShipNode(teamId,lineId)
    if node then

        local function acCallBack()
            if callBack then
                callBack()
            end
        end
        local cb = CCCallFunc:create(acCallBack)

        if self:getShipStatus(teamId,lineId) == 1 then
            local shipMoveTo = CCMoveTo:create(2 / self.playSpeed, self["targetPos"..teamId][lineId])
            node:runAction(shipMoveTo)

            local infoNode = tolua.cast(node:getChildByTag(10), "CCNode")
            if infoNode then
                local infoScaleTo = CCScaleTo:create(2 / self.playSpeed, 1)
                infoNode:runAction(CCSequence:createWithTwoActions(infoScaleTo, cb))
            end
            self:setShipStatus(teamId,lineId,2)
        elseif self:getShipStatus(teamId,lineId) == 2 then
            -- 在战斗位置，则不需要动画
            node:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(1 / self.playSpeed), cb))
        end
    end
end

-- 船开火
function narrowBattleMatchReplayDialog:shipFire(teamId,lineId,callBack)
    
    local node = self:getShipNode(teamId,lineId)
    -- 双方都是战斗位置的船才能开火
    if node then

        local attackPosTb = {{ccp(156,G_SH-346),ccp(330,G_SH-413),ccp(479,G_SH-543)},{ccp(148,G_SH-357),ccp(334,G_SH-428),ccp(481,G_SH-557)}}
        local attackAngleTb = {{0,-8,-8},{0,-9,-9}}

        local function dieCallBack()
            if callBack then
                callBack()
            end
        end

        local function hpCallBack(toDie)
            if toDie == true then
                self:setShipStatus(teamId,lineId,3)
                -- 处理自己死亡
                self:shipToDie(teamId,lineId,dieCallBack)
            else
                local function loseFireNumCallBack()
                    dieCallBack()
                end
                self:shipLoseFireNum(teamId,lineId,loseFireNumCallBack)
            end
        end

        local function fireCallBack()
            
        end

        G_addOneEff(self.battleLayer, attackPosTb[teamId][lineId], 15, "narrow_attackEff"..teamId.."_", {delay = 0.1 / self.playSpeed, anchorCcp=ccp(0.5, 0.5), isblend=false, childNum=10, isOne=true, rotation=attackAngleTb[teamId][lineId], callBack=fireCallBack})

        -- 处理自己掉血
        self:shipLoseHp(teamId,lineId,hpCallBack)
    end
end

-- 船减少攻击次数动画
function narrowBattleMatchReplayDialog:shipLoseFireNum(teamId,lineId,callBack)
    local node = self:getShipNode(teamId,lineId)
    if node then
        local infoNode = tolua.cast(node:getChildByTag(10), "CCNode")
        if infoNode then
            local userData = self:getUserData(teamId,lineId)
            if userData then
                local pointSp = tolua.cast(infoNode:getChildByTag(20+4-userData.fire), "CCSprite")
                if pointSp then
                    local function acCallBack()
                        if userData.fire >= narrowBattleVoApi:getCfg("fightTimes") then
                            self:shipToDie(teamId,lineId,callBack,true)
                        else
                            if callBack then
                                callBack()
                            end
                        end
                    end
                    G_addOneEff(pointSp, getCenterPoint(pointSp), 10, "narrow_fireEff_", {delay = 0.1 / self.playSpeed, anchorCcp=ccp(0.5, 0.5), isblend=true, childNum=1, isOne=true, blendInfo={GL_SRC_ALPHA,GL_ONE}, callBack=acCallBack})

                    pointSp:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("narrow_replay_mp1.png"))
                    pointSp:setOpacity(0)
                    pointSp:runAction(CCFadeIn:create(1 / self.playSpeed))
                end
            end
        end
    end
end

-- 船掉血
function narrowBattleMatchReplayDialog:shipLoseHp(teamId,lineId,callBack)
    local node = self:getShipNode(teamId,lineId)
    if node then
        local infoNode = tolua.cast(node:getChildByTag(10), "CCNode")
        if infoNode then
            local userData = self:getUserData(teamId,lineId)
            if userData then
                local hpBarSp = tolua.cast(infoNode:getChildByTag(13), "CCSprite")
                if hpBarSp then
                    local function acCallBack()
                        if callBack then
                            callBack(userData.hp <= 0)
                        end
                    end
                    hpBarSp:runAction(CCSequence:createWithTwoActions(CCScaleTo:create(1 / self.playSpeed, userData.hp, 1), CCCallFunc:create(acCallBack)))
                end
            end
        end
    end
end

-- 船播放死亡动画
function narrowBattleMatchReplayDialog:shipToDie(teamId,lineId,callBack,noDestory)
    if noDestory == true and self:checkLineIsMaxTurn(lineId) == true then
        if callBack then
            callBack()
        end
        do return end
    end
    local node = self:getShipNode(teamId,lineId)
    if node then
        local posTb = {{ccp(115,G_SH-376), ccp(304,G_SH-451), ccp(450,G_SH-580)},{ccp(192,G_SH-330), ccp(368,G_SH-391), ccp(515,G_SH-525)}}
        if noDestory ~= true then
            G_addOneEff(self.battleLayer, posTb[teamId][lineId], 15, "narrow_destroyEff_", {delay = 0.1 / self.playSpeed, anchorCcp=ccp(0.5, 0.5), isblend=false, childNum=7, isOne=true})
        end

        local function hideHandler(parent,tag)
            local sp = tolua.cast(parent:getChildByTag(tag), "CCSprite")
            if sp then
                sp:runAction(CCFadeOut:create(1 / self.playSpeed))
            end
        end

        hideHandler(node,11)
        hideHandler(node,12)

        local infoNode = tolua.cast(node:getChildByTag(10), "CCNode")
        if infoNode then
            hideHandler(infoNode,13)
            hideHandler(infoNode,15)
            hideHandler(infoNode,21)
            hideHandler(infoNode,22)
            hideHandler(infoNode,23)

            local nameLb = tolua.cast(infoNode:getChildByTag(14), "CCLabelTTF")
            if nameLb then
                local function fadeCallBack()
                    if callBack then
                        callBack()
                    end
                    self:shipDead(teamId,lineId)
                end
                nameLb:runAction(CCSequence:createWithTwoActions(CCFadeOut:create(1 / self.playSpeed), CCCallFunc:create(fadeCallBack)))
            end
        end
    end
end

function narrowBattleMatchReplayDialog:refreshPlayOrPauseBtn(tag)
    for i = 23, 26, 3 do
        local btnItem = tolua.cast(self.playMenu:getChildByTag(i), "CCMenuItem")
        if btnItem then
            btnItem:setEnabled(tag ~= i)
            btnItem:setVisible(tag ~= i)
            if i == tag then
                btnItem:setPositionX(self.funcBtnPosXTb[6])
            else
                btnItem:setPositionX(self.funcBtnPosXTb[3])
            end
        end
    end
end

function narrowBattleMatchReplayDialog:play()
    if self.playStatus == 0 or self.playStatus == 2 then
        self.playStatus = 1
    end
    self:refreshPlayOrPauseBtn(23)
end

function narrowBattleMatchReplayDialog:pause()
    if self.playStatus == 1 then
        self.playStatus = 2
    end
    self:refreshPlayOrPauseBtn(26)
end

function narrowBattleMatchReplayDialog:replay()
    self:gotoTurn(0)
end

function narrowBattleMatchReplayDialog:gotoTurn(turn)
    self.pauseTick = true
    G_showLoginLoading()
    self.playTurn = turn
    self.playIdx = 0
    self.playing = false
    self:play()
    self.playStatus = 1
    self.shipTb = {{},{}}
    self.shipStatus = {{0,0,0},{0,0,0}}
    self.personVsNumTb = {}
    self:refreshTabBtnLb()
    self:initBattleLayer()
    self:refreshSchedule()
    self.pauseTick = false
    G_cancleLoginLoading()
end

function narrowBattleMatchReplayDialog:gotoNextTurn()
    self.playTurn = self.playTurn + 1
    if self.playTurn > self.playMaxTurn then
        self.playTurn = self.playMaxTurn
    end
    if self.playTurn > 0 then
        self:gotoTurn(self.playTurn - 1)
    end
end

function narrowBattleMatchReplayDialog:gotoMyTurn()
    local myTurn = self:getMyTurn()
    if myTurn and myTurn > 0 then
        self:gotoTurn(myTurn - 1)
    else
        G_showTipsDialog(getlocal("narrowBattle_matchReplayPrompt2"))
    end
end

function narrowBattleMatchReplayDialog:getMyTurn()
    if self.playData then
        local myLineId = narrowBattleVoApi:getUserOfLine(playerVoApi:getUid())
        local data = self:getTurnData(myLineId)
        for k, v in pairs(data) do
            if v.userList then
                for teamId = 1, 2, 1 do
                    local userData = v.userList[teamId]
                    if userData and G_checkIsSameNumber(userData.uid, playerVoApi:getUid()) == true then
                        return k
                    end
                end
            end
        end
    end
end

function narrowBattleMatchReplayDialog:tick()
    
    if self:checkCanRefresh() == false then
        do return end
    end

    if G_isNull(self.contentBg) == true then
        do return end
    end

    if self.pauseTick == true then
        do return end
    end

    if self.playing == true then
        do return end
    end

    if self.playStatus ~= 1 then
        self.playing = false
        do return end
    end
    
    if self.playStatus == 4 then
        do return end
    end
    
    -- 未开始 -> 创建船
    if self.playIdx == 0 then
        self.playing = true
        self.playTurn = self.playTurn + 1

        self:refreshSchedule(true)

        local function actionCallBack()
            self.playIdx = 1
            self.playing = false
        end
        local flag = true
        for lineId = 1, 3, 1 do
            local turnData = self:getTurnData(lineId, self.playTurn)
            if turnData and turnData.isSpecial ~= true then
                for teamId = 1, 2, 1 do
                    local userData = turnData.userList[teamId]
                    if userData then
                        if flag then
                            flag = false
                            self:createShip(teamId, lineId, userData, actionCallBack)
                        else
                            self:createShip(teamId, lineId, userData)
                        end
                    end
                end
            elseif self.playTurn == 1 or (turnData and turnData.isSpecial == true) then -- 第一轮没有数据，说明此路线未发生战斗，但需要显示有人的一方 or 当失败方最后一位玩家因为没有攻击次数导致死亡，需要特殊处理，增加一个空回合，然后将胜利方未发生战斗的玩家显示出来
                local logData = narrowBattleVoApi:getBattleLogFormatData(self.matchTurn, self.turnIdx)
                if logData and logData[lineId] and logData[lineId][1] then
                    local oneData = logData[lineId][1]
                    for teamId = 1, 2, 1 do
                        local userData = oneData.userList[teamId]
                        if userData then
                            if flag then
                                flag = false
                                self:createShip(teamId, lineId, userData, actionCallBack)
                            else
                                self:createShip(teamId, lineId, userData)
                            end
                        end
                    end
                end
            else
                -- 本回合没有数据，说明此路线战斗已结束，但是要查找之前回合数据，看看有没有还有血的人，防止显示不对
                for teamId = 1, 2, 1 do
                    local userData = self:getLineLastUserData(lineId,self.playTurn,teamId)
                    if userData then
                        self:createShip(teamId, lineId, userData, nil, true)
                    end
                end
            end
        end
        do return end
    end

    -- 船创建完成 -> 移动到战斗位置
    if self.playIdx == 1 then
        self.playing = true

        local function actionCallBack()
            if self:checkNoRealBattle() == true then
                self.playIdx = 3
                self.playing = false
            else
                self.playIdx = 2
                self.playing = false
            end
        end
        local flag = true
        self:refreshTabBtnLb()
        for lineId = 1, 3, 1 do
            self:initTabLayer(self.layerTb[lineId],lineId)
            local turnData = self:getTurnData(lineId, self.playTurn)
            if turnData and turnData.isSpecial ~= true then
                for teamId = 1, 2, 1 do
                    local userData = turnData.userList[teamId]
                    if userData then
                        if flag then
                            flag = false
                            self:shipMoveToFightPos(teamId, lineId, actionCallBack)
                        else
                            self:shipMoveToFightPos(teamId, lineId)
                        end
                    end
                end
            elseif self.playTurn == 1 or (turnData and turnData.isSpecial == true) then -- 第一轮没有数据，说明此路线未发生战斗，但需要显示有人的一方
                local logData = narrowBattleVoApi:getBattleLogFormatData(self.matchTurn, self.turnIdx)
                if logData and logData[lineId] and logData[lineId][1] then
                    local oneData = logData[lineId][1]
                    for teamId = 1, 2, 1 do
                        local userData = oneData.userList[teamId]
                        if userData then
                            if flag then
                                flag = false
                                self:shipMoveToFightPos(teamId, lineId, actionCallBack)
                            else
                                self:shipMoveToFightPos(teamId, lineId)
                            end
                        end
                    end
                end
            end
        end
        do return end
    end

    -- 船移动完成 -> 开火战斗
    if self.playIdx == 2 then
        self.playing = true

        local function actionCallBack()
            self.playIdx = 3
            self.playing = false
        end
        local flag = true
        for lineId = 1, 3, 1 do
            local turnData = self:getTurnData(lineId, self.playTurn)
            if turnData and turnData.isSpecial ~= true then
                for teamId = 1, 2, 1 do
                    local userData = turnData.userList[teamId]
                    -- 双方都有准备好的船才能战斗
                    if userData and self:getShipStatus(teamId,lineId) == 2 and self:getShipStatus(3-teamId,lineId) == 2 then
                        if flag then
                            flag = false
                            self:shipFire(teamId, lineId, actionCallBack)
                        else
                            self:shipFire(teamId, lineId)
                        end
                    end
                end
            end
        end
        do return end
    end

    -- 船战斗完成
    if self.playIdx == 3 then

        self:refreshSchedule()

        if self:checkEnd() then
            self:refreshTabBtnLb(true)
            self.playStatus = 4
            self:pause()
            narrowBattleVoApi:showReplayResultSD(self.layerNum+1,self.matchTurn,self.turnIdx,self)
        end

        self.playIdx = 0
    end
end

function narrowBattleMatchReplayDialog:initPlayData()
    if self.playData == nil then
        self.playData = narrowBattleVoApi:getReportPlayData(self.matchTurn, self.turnIdx, true)
        for lineId, v in pairs(self.playData) do
            local len = #v
            if self.playLineTurnMax[lineId] == nil then
                self.playLineTurnMax[lineId] = len
            end
            if self.playMaxTurn < len then
                self.playMaxTurn = len
            end
        end        
        self.playTurn = 0
    end
end

-- 获取下方展示的玩家列表
function narrowBattleMatchReplayDialog:getTurnData(lineId,turn)
    local bRet = {}
    if self.playData and self.playData[lineId] then
        if turn then
            bRet = self.playData[lineId][turn]
        else
            bRet = self.playData[lineId]
        end
    end
    return bRet
end

function narrowBattleMatchReplayDialog:getTurnNumMax(lineId)
    local bRet = 0
    if self.playLineTurnMax and self.playLineTurnMax[lineId] then
        bRet = self.playLineTurnMax[lineId]
    end
    return bRet
end

function narrowBattleMatchReplayDialog:setShipNode(teamId,lineId,node)
    if self.shipTb and self.shipTb[teamId] then
        self.shipTb[teamId][lineId] = node
    end
end

function narrowBattleMatchReplayDialog:getShipNode(teamId,lineId)
    if self.shipTb and self.shipTb[teamId] and self.shipTb[teamId][lineId] and G_isNull(self.shipTb[teamId][lineId]) == false then
        return self.shipTb[teamId][lineId]
    end
end

function narrowBattleMatchReplayDialog:getUserData(teamId,lineId,turn)
    local turnData = self:getTurnData(lineId,turn or self.playTurn)
    if turnData and turnData.userList and turnData.userList[teamId] then
        return turnData.userList[teamId]
    end
end

-- 获取某方接下来的四个玩家
function narrowBattleMatchReplayDialog:getTeamNextUserList(teamId,lineId)
    local bRet = {}
    if self.playTurn > self:getTurnNumMax(lineId) then
        local turn = self:getTurnNumMax(lineId)
        local turnData = self:getTurnData(lineId,turn)
        local userData = self:getUserData(teamId, lineId, turn)
        if turnData and userData and G_checkIsSameNumber(turnData.winner, userData.id) then
            table.insert(bRet, userData)
        end
    else
        for turn = self.playTurn, self.playMaxTurn, 1 do
            local userData = self:getUserData(teamId, lineId, turn)
            if userData then
                if #bRet == 0 then
                    table.insert(bRet, userData)
                else
                    local lastUserData = bRet[#bRet]
                    if G_checkIsSameString(userData.uid, lastUserData.uid) ~= true and G_checkIsSameString(userData.name, lastUserData.name) ~= true then
                        table.insert(bRet, userData)
                    end
                end
            end
        end
    end
    if #bRet < 4 then
        local logData = narrowBattleVoApi:getBattleLogFormatData(self.matchTurn,self.turnIdx)
        if logData and logData[lineId] then
            for k, v in pairs(logData[lineId]) do
                if v.userList and v.userList[teamId] then
                    local userData = v.userList[teamId]
                    table.insert(bRet, userData) -- 未发生战斗的也要显示出来
                end
            end
        end
    end
    return bRet
end

-- 设置船状态
-- 0=未初始化 1=初始位置 2=战斗位置 3=已死亡
function narrowBattleMatchReplayDialog:setShipStatus(teamId,lineId,status)
    if self.shipStatus and self.shipStatus[teamId] then
        self.shipStatus[teamId][lineId] = status
    end
end

-- 获取船状态
-- 0=未初始化 1=初始位置 2=战斗位置 3=已死亡
function narrowBattleMatchReplayDialog:getShipStatus(teamId,lineId)
    local node = self:getShipNode(teamId,lineId)
    if node then
        if self.shipStatus and self.shipStatus[teamId] and self.shipStatus[teamId][lineId] then
            return self.shipStatus[teamId][lineId]
        end
    end
    return 0
end

function narrowBattleMatchReplayDialog:checkEnd()
    if self.playTurn >= self.playMaxTurn then
        return true
    end
    return false
end

function narrowBattleMatchReplayDialog:shipDead(teamId, lineId)
    local node = self:getShipNode(teamId,lineId)
    if node then
        self:setShipStatus(teamId,lineId, 3)
        node:setPositionX(-9999)
        node:setVisible(false)
    end
end

function narrowBattleMatchReplayDialog:checkLineIsMaxTurn(lineId)
    if self.playTurn >= self:getTurnNumMax(lineId) then
        return true
    else
        return false
    end
end

function narrowBattleMatchReplayDialog:getLinePersonVsNumStr(lineId)
    if self.personVsNumTb[lineId] == nil then
        self.personVsNumTb[lineId] = {}
    end
    for i = 1, 2, 1 do
        if self.personVsNumTb[lineId][i] == nil then
            self.personVsNumTb[lineId][i] = narrowBattleVoApi:getReplayPersonTotalNum(self.matchTurn,self.turnIdx,lineId,i)
        end
        local userData = self:getUserData(i,lineId,self.playTurn)
        if userData then
            local totalNum = narrowBattleVoApi:getReplayPersonTotalNum(self.matchTurn,self.turnIdx,lineId,i)
            self.personVsNumTb[lineId][i] = totalNum - userData.idx + 1
        end
    end
    return getlocal("platWar_ratioFont", self.personVsNumTb[lineId])
end

function narrowBattleMatchReplayDialog:refreshTabBtnLb(isEnd)
    if self.tabItemTb then
        for k, v in pairs(self.tabItemTb) do
            if G_isNull(v) == false then
                local lb = tolua.cast(v:getChildByTag(31), "CCLabelTTF")
                if lb then
                    if isEnd == true then
                        local vsNumTb = narrowBattleVoApi:getReplayResultDetailData(self.matchTurn, self.turnIdx)
                        local lNum, rNum = 0, 0
                        if vsNumTb[k] then
                            if vsNumTb[k][1] then
                                lNum = vsNumTb[k][1][1] or 1
                            end
                            if vsNumTb[k][2] then
                                rNum = vsNumTb[k][2][1] or 1
                            end
                        end
                        lb:setString(getlocal("platWar_ratioFont", {lNum, rNum}))
                    else
                        lb:setString(self:getLinePersonVsNumStr(k))
                    end
                end
            end
        end
    end
end

function narrowBattleMatchReplayDialog:checkNoRealBattle()
    if self.playLineTurnMax then
        for k, v in pairs(self.playLineTurnMax) do
            if v > 0 then
                return false
            end
        end
    end
    return true
end

-- 从turn-1开始找，找到第一个人判断是否存活，存活的话返回，否则返回nil
function narrowBattleMatchReplayDialog:getLineLastUserData(lineId,turn,teamId)
    for i = turn-1, 1, -1 do
        local turnData = self:getTurnData(lineId, i)
        if turnData and turnData.userList and turnData.userList[teamId] then
            local data = turnData.userList[teamId]
            -- 还有生命
            if data.hp and data.hp > 0 then
                -- 还有攻击次数，则必为存活
                if data.fire and data.fire < narrowBattleVoApi:getCfg("fightTimes") then
                    return data
                elseif data.fire == narrowBattleVoApi:getCfg("fightTimes") then
                    -- 攻击次数用尽，需要判断
                    local nextTurn = i + 1
                    local nextTurnData = self:getTurnData(lineId, nextTurn)
                    -- 如果下一场有特殊标识，说明此玩家虽然赢了，但是攻击次数用尽，对方还有人，所以不显示此玩家留存
                    if nextTurnData and nextTurnData.isSpecial == true then
                        do return end
                    else
                        -- 没有特殊标识，说明此玩家是最后胜利者
                        return data
                    end
                end
            elseif turnData.winner == teamId then -- 没有生命，但是也赢了，需要判断
                local nextTurn = i + 1
                local nextTurnData = self:getTurnData(lineId, nextTurn)
                if nextTurnData and nextTurnData.isSpecial == true then
                    do return end
                else
                    -- 没有特殊标识，说明此玩家是最后胜利者
                    return data
                end
            end
            do return end
        elseif turnData and turnData.isSpecial == true then -- 如果有特殊标识，则去logData取玩家展示
            local logData = narrowBattleVoApi:getBattleLogFormatData(self.matchTurn, self.turnIdx)
            if logData and logData[lineId] and logData[lineId][1] then
                local oneData = logData[lineId][1]
                if oneData and oneData.userList and oneData.userList[teamId] then
                    return oneData.userList[teamId]
                end
            end
        end
    end
end