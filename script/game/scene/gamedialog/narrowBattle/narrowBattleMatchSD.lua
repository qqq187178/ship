-- 狭路相逢 赛况小界面
narrowBattleMatchSD=newSmallDialog:new()

function narrowBattleMatchSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.selectTabIdx = 1
    nc.leftTimeTb = {}

    G_ap("public/narrowBattle/narrowBattleImage4")
    return nc
end

function narrowBattleMatchSD:initOtherParams(params)
end

function narrowBattleMatchSD:disposeOther()
    base:removeFromNeedRefresh(self)
    G_rp("public/narrowBattle/narrowBattleImage4")
end

function narrowBattleMatchSD:initContent()

    local function clickHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        narrowBattleVoApi:showMatchRankSD(self.layerNum+1)
    end
    local btnItem = G_addBtn(self.contentBg, self.layerNum, ccp(self.conW/2, 30), getlocal("narrowBattle_gradeRwdHeader1"), "newUI_btn5.png", "newUI_btn5.png", clickHandler, {useBtn6=true, anchorCcp=ccp(0.5,0.5), touchNum=9})
    
    local tabNum = 5
    local layerTb = {}
    local tabItemTb = {}
    local function onClickTab(tag)
        PlayEffect(audioCfg.mouseClick)
        if layerTb[tag] == nil then
            local layer = CCLayer:create()
            layer:setContentSize(CCSizeMake(self.conW, self.conH-50-60))
            if self.selectTabIdx == tag then
                layer:setPosition(0,60)
                layer:setVisible(true)
            else
                layer:setPosition(-9999,-9999)
                layer:setVisible(false)
            end
            self.bgLayer:addChild(layer)
            self:initTabLayer(layer,tag)
            layerTb[tag] = layer
        end
        if self.selectTabIdx ~= tag then
            for k,v in pairs(tabItemTb) do
                local tabBtnLabel=tolua.cast(v:getChildByTag(31),"CCLabelTTF")
                if v:getTag()==tag then
                    v:setEnabled(false)
                    self.selectTabIdx = tag
                    if tabBtnLabel then
                        tabBtnLabel:setColor(self.parent:getTabLbColor(2))
                    end
                else
                    v:setEnabled(true)
                    if tabBtnLabel then
                        tabBtnLabel:setColor(self.parent:getTabLbColor(1))
                    end
                end
            end
            for k,v in pairs(layerTb) do
                if k == tag then
                    v:setPosition(0,60)
                    v:setVisible(true)
                else
                    v:setPosition(-9999,-9999)
                    v:setVisible(false)
                end
            end
        end
    end
    local pic1, pic2="narrow_replay_tabBtn1.png", "narrow_replay_tabBtn2.png"
    local posXTb = G_getIconSequencePosx(2,107,self.conW/2,tabNum)
    local tabArray = CCArray:create()
    for k = 1, tabNum, 1 do

        local selectN = CCSprite:createWithSpriteFrameName(pic1)
        local selectS = CCSprite:createWithSpriteFrameName(pic2)
        local selectD = CCSprite:createWithSpriteFrameName(pic2)
        local tabItem = CCMenuItemSprite:create(selectN,selectS,selectD)
        tabItem:registerScriptTapHandler(onClickTab)
        tabItem:setAnchorPoint(ccp(0.5,1))
        tabItem:setPosition(posXTb[k],self.conH-3)
        tabItem:setTag(k)
        tabItem:setEnabled(k~=self.selectTabIdx)
        tabArray:addObject(tabItem)
        local scaleX = 105/G_getW(tabItem)
        tabItem:setScaleX(scaleX)

        local tabStr = getlocal("ac_hyhx_lab11",{k})
        local lb = G_addWrapLb(tabItem, ccp(G_getW(tabItem)/2,G_getH(tabItem)/2), tabStr, G_getLS(22,18), G_getW(tabItem), {fColor=k==self.selectTabIdx and self.parent:getTabLbColor(2) or self.parent:getTabLbColor(1), tag = 31, anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
        lb:setScaleX(1/scaleX)

        tabItemTb[k] = tabItem
    end
    local tabMenu = CCMenu:createWithArray(tabArray)
    tabMenu:setPosition(ccp(0,0))
    tabMenu:setTouchPriority(-(self.layerNum-1)*20-9)
    self.contentBg:addChild(tabMenu,1)

    onClickTab(self.selectTabIdx)

    self.addTableViewForbidSp = true -- 增加屏蔽层
    self.tvForbidCfg = { {self.conH, 60}, 5}

    base:addNeedRefresh(self)
end

function narrowBattleMatchSD:initTabLayer(layer,turnIdx)

    local tv = nil

    local statusBg = G_addSp(layer, ccp(self.conW/2,G_getH(layer)), "newUI_line2.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=1})
    local scaleX = self.conW/G_getW(statusBg)
    statusBg:setScaleX(scaleX)

    local turnStatus, leftTime = narrowBattleVoApi:getMatchStatusByTurn(turnIdx)
    local statusStr = getlocal("narrowBattle_matchStatus"..turnStatus,{G_formatActiveDate(leftTime)})
    local statusLb = G_addWrapLb(statusBg, ccp(G_getW(statusBg)/2,G_getH(statusBg)/2), statusStr, G_getLS(22,18), self.conW-50, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
    statusLb:setScaleX(1/scaleX)
    self.leftTimeTb[turnIdx] = statusLb

    local tvHeight = G_getH(layer) - G_getH(statusBg) - 5
    local cellHeight = 125
    local tvNum = narrowBattleVoApi:getMatchCellNumByTurn(turnIdx)
    local function tvCallBack(handler, fn, idx, cel)
        if fn=="numberOfCellsInTableView" then
            return tvNum
        elseif fn=="tableCellSizeForIndex" then
            return  CCSizeMake(self.conW, cellHeight)
        elseif fn=="tableCellAtIndex" then
        
            local cell=CCTableViewCell:new()
            cell:autorelease()
            
            local cellIdx = idx + 1

            local cellBg = G_addSp(cell, ccp(self.conW/2, cellHeight/2), "narrow_match_cell.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})

            local bgWidth, bgHeight = G_getW(cellBg), G_getH(cellBg)

            local vsSp = G_addSp(cellBg, ccp(bgWidth/2+5, bgHeight/2), "narrow_match_vs.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1, scale=0.6})

            local leftData, rightData = narrowBattleVoApi:getMatchCellData(turnIdx,cellIdx)

            local leftFlagInfo = G_Json.decode(leftData[7])
            local leftFlagSp = narrowBattleVoApi:addAllianceFlag(cellBg, leftFlagInfo, 65)
            G_addWrapLb(cellBg, ccp(225,bgHeight/2+15), "S"..leftData[1], 22, 100, {anchorCcp=ccp(1,0), childNum=1, lbType="right", lbTypeV="bottom"})
            G_addWrapLb(cellBg, ccp(225,bgHeight/2+5), leftData[3], G_getLS(20,16), 120, {anchorCcp=ccp(1,1), childNum=1, lbType="right", lbTypeV="top"})

            local rightFlagInfo = G_Json.decode(rightData[7])
            local rightFlagSp = narrowBattleVoApi:addAllianceFlag(cellBg, rightFlagInfo, bgWidth-65)
            G_addWrapLb(cellBg, ccp(305,bgHeight/2+15), "S"..rightData[1], 22, 100, {anchorCcp=ccp(0,0), childNum=1, lbType="left", lbTypeV="bottom"})
            G_addWrapLb(cellBg, ccp(305,bgHeight/2+5), rightData[3], G_getLS(20,16), 120, {anchorCcp=ccp(0,1), childNum=1, lbType="left", lbTypeV="top"})

            local mineParentSp = nil
            if tonumber(leftData[2]) == tonumber(playerVoApi:getPlayerAid()) then
                mineParentSp = leftFlagSp
            elseif tonumber(rightData[2]) == tonumber(playerVoApi:getPlayerAid()) then
                mineParentSp = rightFlagSp
            end
            if mineParentSp then
                G_addSp(cellBg, ccp(G_getPx(mineParentSp)+35,G_getPy(mineParentSp)+40), "narrow_focus.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=11})
            end

            local leftIdx = narrowBattleVoApi:getMatchAllianceIdx(leftData)
            local rightIdx = narrowBattleVoApi:getMatchAllianceIdx(rightData)
            local victoryParentSp = nil
            local winner = narrowBattleVoApi:getMatchWinnerByTurn(turnIdx,cellIdx)

            if winner == 1 then
                G_addSp(cellBg, ccp(G_getPx(leftFlagSp)-35,G_getPy(leftFlagSp)+40), "narrow_match_victory.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=11})
            elseif winner == 2 then
                G_addSp(cellBg, ccp(G_getPx(rightFlagSp)-35,G_getPy(rightFlagSp)+40), "narrow_match_victory.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=11})
            elseif winner == 0 then
                G_addSp(cellBg, ccp(G_getPx(leftFlagSp)-35,G_getPy(leftFlagSp)+40), "narrow_match_victory.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=11})
                G_addSp(cellBg, ccp(G_getPx(rightFlagSp)-35,G_getPy(rightFlagSp)+40), "narrow_match_victory.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=11})
            end
            
            if winner and winner >= 0 then
                local function clickHandler()
                    if tv and tv:getScrollEnable()==true and tv:getIsScrolled()==false then
                        if G_checkClickEnable()==false then
                            do return end
                        else
                            base.setWaitTime=G_getCurDeviceMillTime()
                        end
                        PlayEffect(audioCfg.mouseClick)
                        if winner and winner >= 0 then
                            narrowBattleVoApi:showMatchReplayDialog(self.layerNum+1, turnIdx, cellIdx)
                        else
                            G_showTipsDialog(getlocal("narrowBattle_matchStatus4"))
                        end
                    end
                end
                G_addBtn(cellBg, self.layerNum, ccp(G_getPx(vsSp), 5), nil, "narrow_video.png", "narrow_video.png", clickHandler, {useBtn6=true, anchorCcp=ccp(0.5,0), touchNum=3})
            end
            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end
    local hd= LuaEventHandler:createHandler(tvCallBack)
    tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.conW, tvHeight),nil)
    tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    tv:setPosition(0,0)
    tv:setMaxDisToBottomOrTop(50)
    layer:addChild(tv)

    if tvNum <= 0 then
        G_addWrapLb(layer, ccp(G_getW(layer)/2, G_getH(layer)/2), getlocal("narrowBattle_matchNoData"), G_t4, 450, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
    end
end

function narrowBattleMatchSD:tick()
    if G_isNull(self.dialogLayer) == true then
        do return end
    end
    if self.leftTimeTb then
        for k,v in pairs(self.leftTimeTb) do
            local turnStatus, leftTime = narrowBattleVoApi:getMatchStatusByTurn(k)
            local statusStr = getlocal("narrowBattle_matchStatus"..turnStatus,{G_formatActiveDate(leftTime)})
            if G_isNull(v) == false then
                v:setString(statusStr)
            end
        end
    end
end




