-- 狭路相逢 战报界面
narrowBattleReportDialog=commonDialog:new()

function narrowBattleReportDialog:new(turn,idx)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.matchTurn = turn -- 比赛的哪一轮
    nc.turnIdx = idx -- 此轮的第几场
    nc.selectTabIdx = 1 -- 选择哪一路的页签

    -- G_ap("public/supplyShop/supplyShopImages")
    return nc
end

function narrowBattleReportDialog:dispose()
    G_displayAllCommonDialog()
    base:removeFromNeedRefresh(self)
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
    -- G_rp("public/supplyShop/supplyShopImages")
end

function narrowBattleReportDialog:initTableView()
    if G_isNull(self.panelLineBg) == false then
        self.panelLineBg:setVisible(false)
    end
    -- G_addSp_noPlist(self.bgLayer, "public/narrowBattle/narrow_bkg_7.jpg", ccp(0,G_SH-80), {anchorCcp=ccp(0,1), childNum=0})
    self:initContent()
    -- base:addNeedRefresh(self)
end

function narrowBattleReportDialog:initContent()

    if G_isNull(self.contentBg) == false then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end

    self.contentBg=CCLayer:create()
    self.contentBg:setContentSize(CCSizeMake(G_SW,G_SH))
    self.contentBg:setAnchorPoint(ccp(0,0))
    self.contentBg:setPosition(0,0)
    self.bgLayer:addChild(self.contentBg, 1)

    self.leftData, self.rightData = narrowBattleVoApi:getMatchCellData(self.matchTurn,self.turnIdx)
    self.leftIdx = narrowBattleVoApi:getMatchAllianceIdx(self.leftData)
    self.rightIdx = narrowBattleVoApi:getMatchAllianceIdx(self.rightData)
    local topBgSp = G_addSp(self.contentBg,ccp(G_SW/2,G_SH-85),"narrow_report_topBg.png",{anchorCcp=ccp(0.5,1),noTouch=true,childNum=0})

    local winner = narrowBattleVoApi:getMatchWinnerByTurn(self.matchTurn, self.turnIdx)
    local scoreTb = {0,0}
    if winner then
        if winner == 0 then -- 平手
            scoreTb[1] = narrowBattleVoApi:getMatchWinnerQiZhiNum(self.matchTurn, self.turnIdx)
            scoreTb[2] = narrowBattleVoApi:getMatchLoserQiZhiNum(self.matchTurn, self.turnIdx)
        else
            scoreTb[winner] = narrowBattleVoApi:getMatchWinnerQiZhiNum(self.matchTurn, self.turnIdx)
            scoreTb[narrowBattleVoApi:getCfg("branchs") - winner] = narrowBattleVoApi:getMatchLoserQiZhiNum(self.matchTurn, self.turnIdx)
        end
    end

    for i = 1, 2, 1 do
        local cellData = i == 1 and self.leftData or self.rightData
        local cellIdx = i == 1 and self.leftIdx or self.rightIdx
        local flagInfo = G_Json.decode(cellData[7])
        local flagPosX = i == 1 and 70 or G_getW(topBgSp) - 70
        local flagSp = narrowBattleVoApi:addAllianceFlag(topBgSp, flagInfo, flagPosX)
        local posX = i == 1 and 125 or G_getW(topBgSp) - 125
        local anchorX = i == 1 and 0 or 1
        local lbType = i == 1 and "left" or "right"
        G_addWrapLb(topBgSp, ccp(posX,G_getH(topBgSp)/2+10), "S"..cellData[1], 24, 130, {anchorCcp=ccp(anchorX,0), childNum=1, lbType=lbType, lbTypeV="bottom"})
        G_addWrapLb(topBgSp, ccp(posX,G_getH(topBgSp)/2), cellData[3], G_getLS(22,18), 130, {anchorCcp=ccp(anchorX,1), childNum=1, lbType=lbType, lbTypeV="top"})
        G_addWrapLb(topBgSp, ccp(G_SW/2+30*math.pow(-1,i),G_getH(topBgSp)/2), scoreTb[i], 32, 50, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center", fColor=G_newGoldColor, isBold=true})

        if narrowBattleVoApi:getMatchWinnerByTurn(self.matchTurn,self.turnIdx) == i then
            G_addSp(topBgSp, ccp(G_getPx(flagSp)-35,G_getPy(flagSp)+40), "narrow_match_victory.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=11})
        end
    end

    self.reportData = narrowBattleVoApi:getReportPlayData(self.matchTurn, self.turnIdx) --narrowBattleVoApi:getReportData(self.matchTurn, self.turnIdx)
    self:initLineContent()
end

function narrowBattleReportDialog:initLineContent()
    local tabNum = 3
    local layerTb = {}
    local tabItemTb = {}
    local function onClickTab(tag)
        PlayEffect(audioCfg.mouseClick)
        if layerTb[tag] == nil then
            local layer = CCLayer:create()
            layer:setContentSize(CCSizeMake(G_SW, G_SH))
            if self.selectTabIdx == tag then
                layer:setPosition(0,0)
                layer:setVisible(true)
            else
                layer:setPosition(-9999,-9999)
                layer:setVisible(false)
            end
            self.contentBg:addChild(layer)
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
                        tabBtnLabel:setColor(self:getTabLbColor(2))
                    end
                else
                    v:setEnabled(true)
                    if tabBtnLabel then
                        tabBtnLabel:setColor(self:getTabLbColor(1))
                    end
                end
            end
            for k,v in pairs(layerTb) do
                if k == tag then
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
        tabItem:setPosition(posXTb[k],G_SH-230)
        tabItem:setTag(k)
        tabItem:setEnabled(k~=self.selectTabIdx)
        tabArray:addObject(tabItem)

        G_addWrapLb(tabItem, ccp(G_getW(tabItem)/2,G_getH(tabItem)/2), getlocal("narrowBattle_line"..k), G_getLS(22,18), G_getW(tabItem), {fColor=k==self.selectTabIdx and self:getTabLbColor(2) or self:getTabLbColor(1), tag = 31, anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

        tabItemTb[k] = tabItem
    end
    local tabMenu = CCMenu:createWithArray(tabArray)
    tabMenu:setPosition(ccp(0,0))
    tabMenu:setTouchPriority(-(self.layerNum-1)*20-9)
    self.contentBg:addChild(tabMenu,1)

    onClickTab(self.selectTabIdx)
end

function narrowBattleReportDialog:initTabLayer(layer,tabIdx)
    local tv = nil
    local tvHeight = G_SH-260
    local cellHeight = 116
    local tvNum = SizeOfTable(self.reportData[tabIdx])
    local function tvCallBack(handler, fn, idx, cel)
        if fn=="numberOfCellsInTableView" then
            return tvNum
        elseif fn=="tableCellSizeForIndex" then
            return  CCSizeMake(G_SW, cellHeight)
        elseif fn=="tableCellAtIndex" then
        
            local cell=CCTableViewCell:new()
            cell:autorelease()
            
            local cellIdx = idx + 1
            local cellData = self.reportData[tabIdx][cellIdx]
            if cellData then
                local cellBg = G_addSp(cell, ccp(G_SW/2, cellHeight/2), "narrow_report_cellBg.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})

                local bgWidth, bgHeight = G_getW(cellBg), G_getH(cellBg)
                G_addSp(cellBg, ccp(bgWidth/2, bgHeight/2+5), "narrow_match_vs.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1, scale=0.6})

                local function clickHandler()
                    if tv and tv:getScrollEnable()==true and tv:getIsScrolled()==false then
                        if G_checkClickEnable()==false then
                            do return end
                        else
                            base.setWaitTime=G_getCurDeviceMillTime()
                        end
                        PlayEffect(audioCfg.mouseClick)
                        narrowBattleVoApi:playBattle(self.layerNum+1,cellData.rid)
                    end
                end
                G_addBtn(cellBg, self.layerNum, ccp(bgWidth/2, 20), nil, "narrow_video.png", "narrow_video.png", clickHandler, {useBtn6=true, anchorCcp=ccp(0.5,0.5), touchNum=3})
                
                for i = 1, 2, 1 do

                    local userData = cellData.userList[i]

                    local idPosX = i == 1 and 40 or bgWidth - 40
                    G_addWrapLb(cellBg, ccp(idPosX, bgHeight/2+1), userData.idx, 22, 60, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

                    local params = {}
                    params.headWidth = 80
                    params.posX = i == 1 and 80 or bgWidth - 80 - params.headWidth
                    params.posY = bgHeight/2+params.headWidth/2
                    params.parent = cellBg
                    params.pic = userData.pic or 201
                    params.border = userData.bpic or ""
                    params.add = userData.apic or ""
                    G_addPhotoCommon(params)

                    local lbPosX = i == 1 and 165 or bgWidth - 165
                    local lbAnchorX = i == 1 and 0 or 1
                    local lbType = i == 1 and "left" or "right"
                    G_addWrapLb(cellBg, ccp(lbPosX, bgHeight/2+params.headWidth/2), userData.name, G_getLS(19,16), 115, {anchorCcp=ccp(lbAnchorX,1), childNum=1, lbType=lbType, lbTypeV="top", fColor=G_ColorYellowPro})
                    G_addWrapLb(cellBg, ccp(lbPosX, bgHeight/2-params.headWidth/2), getlocal("platWar_power",{FormatNumber(userData.fight)}), G_getLS(18,15), 115, {anchorCcp=ccp(lbAnchorX,0), childNum=1, lbType=lbType, lbTypeV="bottom"})

                    if i == cellData.winner then -- 胜利标识
                        G_addSp(cellBg,ccp(i==1 and 20 or bgWidth-20,bgHeight-20),"narrow_match_victory.png",{anchorCcp=ccp(0.5,0.5),noTouch=true,childNum=0,scale=0.6})
                    end
                end
            end
            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end
    local hd= LuaEventHandler:createHandler(tvCallBack)
    tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW, tvHeight),nil)
    tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    tv:setPosition(0,0)
    tv:setMaxDisToBottomOrTop(50)
    layer:addChild(tv)

    if tvNum <= 0 then
        G_addWrapLb(layer, ccp(G_SW/2,G_SH/2), getlocal("serverWarLocal_noData"), G_t4, 400, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
    end
end