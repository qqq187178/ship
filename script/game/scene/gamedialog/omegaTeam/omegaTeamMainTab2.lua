-- 欧米伽小队本周伤害信息排行页签
omegaTeamMainTab2 = {}

function omegaTeamMainTab2:new(parentLayer)
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    self.parentLayer = parentLayer
    if parentLayer then
        self.layerNum = parentLayer.layerNum
    end
    return nc
end

function omegaTeamMainTab2:init()
    self.bgLayer = CCLayer:create()
    self:initUI()
    local function callback(sData) -- 获取排行数据
        if sData then
            -- sData.data.shipboss
            if sData.data.shiprank then
                self:refreshRank(sData.data.shiprank)
            end
        end
    end
    omegaTeamVoApi:socketGetHurtRankData(callback)
    return self.bgLayer
end

function omegaTeamMainTab2:initUI()
    local tvBg = G_addScale9Sp(self.bgLayer, ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 155), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight - 155 - 110), {anchorCcp=ccp(0.5, 1), childNum=1, opacity=0})
    
    local function showInfoHandler()
        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        self:showInfo()
    end

    local infoBtn = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfoHandler)
    infoBtn:setAnchorPoint(ccp(1, 0.5))

    local infoMenu = CCMenu:createWithItem(infoBtn)
    infoMenu:setPosition(ccp(tvBg:getContentSize().width - 15, G_getH(tvBg) - 20))
    infoMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    tvBg:addChild(infoMenu,1)
    
    -- 上榜最低伤害描述
    local topTipsLb = G_addWrapLb(tvBg, ccp(40, G_getH(tvBg) - 20), getlocal("omegaTeam_lb10", {FormatNumber(omegaTeamVoApi:getRankMinDamage())}), G_getLS(20,16), 500, {anchorCcp=ccp(0, 0.5), fColor=ccc3(197, 130, 98), childNum=1})
    
    -- 排名重置时间描述
    -- local asCfg = omegaTeamVoApi:getOmegaTeamCfg()
    -- local topTipsLb1 = G_addWrapLb(tvBg, ccp(topTipsLb:getPositionX(), topTipsLb:getPositionY() - G_getH(topTipsLb) - 10), getlocal("omegaTeam_lb21", {asCfg.bTime / 3600}), G_getLS(20,16), G_getW(topTipsLb), {anchorCcp=ccp(0, 1), childNum=1})
    -- topTipsLb1:setString("")
    
    -- local rewardLastIdx = 0 --最低排行榜奖励的名次临界值
    -- local rcfg = omegaTeamVoApi:getOmegaTeamCfg("Rank")
    -- rewardLastIdx = rcfg[#rcfg].rank[1] - 1

    -- 标题（排名、头像、姓名、军团、伤害值）
    local titleBg = G_addScale9Sp(tvBg, ccp(G_getW(tvBg)/2, topTipsLb:getPositionY() - G_getH(topTipsLb)/2 - 15), "acDE_cellBkg.png", CCRect(15, 15, 1, 1), CCSizeMake(G_SW, 50), {anchorCcp=ccp(0.5, 1)})
    local titleLbY = G_getH(titleBg)/2
    
    local titleRankLb = G_addWrapLb(titleBg, ccp(80, titleLbY), getlocal("alliance_scene_rank"), G_getLS(20,16), 150, {anchorCcp=ccp(0.5, 0.5), childNum=1, lbType="center", fColor=G_subTitleColor})
    local titleHeadLb = G_addWrapLb(titleBg, ccp(190, titleLbY), getlocal("playerPhoto_p"), G_getLS(20,16), 50, {anchorCcp=ccp(0.5, 0.5), childNum=1, lbType="center", fColor=G_subTitleColor})
    local titleNameLb = G_addWrapLb(titleBg, ccp(280, titleLbY), getlocal("RankScene_name"), G_getLS(20,16), 110, {anchorCcp=ccp(0.5, 0.5), childNum=1, lbType="center", fColor=G_subTitleColor})
    local titleAllianceLb = G_addWrapLb(titleBg, ccp(400, titleLbY), getlocal("alliance_list_scene_name"), G_getLS(20,16), 110, {anchorCcp=ccp(0.5, 0.5), childNum=1, lbType="center", fColor=G_subTitleColor})
    local titleHurtLb = G_addWrapLb(titleBg, ccp(520, titleLbY), getlocal("property_dmgIndirect"), G_getLS(20,16), G_SW-470, {anchorCcp=ccp(0.5, 0.5), childNum=1, lbType="center", fColor=G_subTitleColor})

    -- tabelView
    local tvSize = CCSizeMake(G_getW(tvBg), titleBg:getPositionY() - G_getH(titleBg) - 5)
    self.tvSize = tvSize
    self.cellHeight = 50

    local cellNum = SizeOfTable(self.todayRank)
    local tvX = 0
    local tvY = 3

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, tvSize, nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setPosition(ccp(tvX, tvY))
    self.tv:setMaxDisToBottomOrTop(120)
    tvBg:addChild(self.tv)

    -- self.noDataLb = G_addLb(tvBg, ccp(tvSize.width/2, tvY + tvSize.height/2), getlocal("serverWarLocal_noData"), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5)})
    -- self.noDataLb:setVisible(cellNum <= 0)

    local bottomBg = G_addScale9Sp(self.bgLayer, ccp(G_VisibleSizeWidth / 2, tvBg:getPositionY() - tvBg:getContentSize().height - 10), "acDE_cellBkg.png", CCRect(15, 15, 1, 1), CCSizeMake(tvBg:getContentSize().width, 110), {anchorCcp=ccp(0.5, 1), opacity=255})
    
    -- 刷新按钮
    local function onClickRefresh(tag, obj)
        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local lastRefreshTime = omegaTeamVoApi:getLastRefreshTime()
        local refreshCD = omegaTeamVoApi:getRefreshCD()
        if lastRefreshTime ~= nil and (base.serverTime - lastRefreshTime) < refreshCD and self.refreshBtn then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("omegaTeam_lb22", {(lastRefreshTime + refreshCD) - base.serverTime}),30)
            do return end
        end

        omegaTeamVoApi:setLastRefreshTime()
        local function socketCallback(sData) -- 获取排行数据
            if sData then
                if sData.data.shiprank then
                    self:refreshRank(sData.data.shiprank)
                end
            end
        end
        omegaTeamVoApi:socketGetHurtRankData(socketCallback)
    end
    local refreshBtnScale = 0.7
    local refreshBtn, btnMenu = G_addBtn(bottomBg, self.layerNum, ccp(bottomBg:getContentSize().width - 15, bottomBg:getContentSize().height / 2), getlocal("dailyTaskFlush"), "BigBtnGreen.png", "BigBtnGreen_Down.png", onClickRefresh, {anchorCcp=ccp(1, 0.5), touchNum=4, scale=refreshBtnScale, fsize=20/refreshBtnScale})
    self.refreshBtn = refreshBtn
    
    -- 自己的排名和伤害值
    local myRankLb = G_addLb(bottomBg, ccp(15, btnMenu:getPositionY() + 1), getlocal("shanBattle_myRank", {getlocal("dimensionalWar_out_of_rank")}), G_getLS(20, 18), {anchorCcp=ccp(0, 0)})
    local damageLb = G_addLb(bottomBg, ccp(myRankLb:getPositionX(), btnMenu:getPositionY() - 1), getlocal("omegaTeam_lb7") .. "0", G_getLS(20, 18), {anchorCcp=ccp(0, 1)})

    if self.myRankData then
        if self.myRankData[1] then
            local rankStr = ""
            if tonumber(self.myRankData[1]) <= 0 then
                rankStr = getlocal("dimensionalWar_out_of_rank")
            elseif tonumber(self.myRankData[1]) > 100 then
                rankStr = "100+"
            else
                rankStr = tostring(self.myRankData[1])
            end
            myRankLb:setString(getlocal("shanBattle_myRank", {rankStr}))
        end
        if self.myRankData[2] then
            damageLb:setString(getlocal("omegaTeam_lb7") .. FormatNumber(tonumber(self.myRankData[2]) or 0))
        end
    end
    self.myRankLb = myRankLb
    self.damageLb = damageLb
end

function omegaTeamMainTab2:eventHandler(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        return SizeOfTable(self.todayRank) + 1
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(self.tvSize.width, self.cellHeight)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()

        if idx == 0 then
            self:initSelfRankCell(cell, idx, self.cellHeight)
        else
            self:initRankCell(cell, idx, self.cellHeight)
        end


        return cell
    elseif fn == "ccTouchBegan" then
        self.isMoved = false
        return true
    elseif fn == "ccTouchMoved" then
        self.isMoved = true
    elseif fn == "ccTouchEnded" then
    end
end

function omegaTeamMainTab2:initSelfRankCell(cell,idx,cellH)
    local sx = 20

    local rankStr = ""
    local damageStr = ""
    if self.myRankData then
        if self.myRankData[1] then
            if tonumber(self.myRankData[1]) <= 0 then
                rankStr = getlocal("dimensionalWar_out_of_rank")
            elseif tonumber(self.myRankData[1]) > 100 then
                rankStr = "100+"
            else
                rankStr = tostring(self.myRankData[1])
            end
        end
        if self.myRankData[2] then
            damageStr = FormatNumber(tonumber(self.myRankData[2]) or 0)
        end
    end

    -- 背景
    local backsprite = G_addSp_noPlist(cell, "public/omegaTeam/omg_rankSelf.png", ccp(self.tvSize.width/2, cellH/2), {anchorCcp=ccp(0.5, 0.5), childNum=1})
    backsprite:setScaleY(cellH/G_getH(backsprite))

    local tlbSize=G_getLS(20, 16)

    -- 排名
    local rankPos = ccp(80, cellH/2)
    local rankLb = G_addWrapLb(cell, rankPos, rankStr, tlbSize, 150, {anchorCcp=ccp(0.5, 0.5), childNum=1, lbType="center"})

    -- 头像
    local photo,photoTs = playerVoApi:getPic(true)
    local photoBoxAdd = playerVoApi:getPicOther()
    local photoBox = photoBoxAdd[1]
    local photoAdd = photoBoxAdd[2]
    local photoSp = playerVoApi:getPlayerPhotoSpGroup(photo,{photoBox,photoAdd},"Icon_BG.png",nil)
    photoSp:setScale((cellH - 10)/G_getW(photoSp))
    photoSp:setAnchorPoint(ccp(0.5, 0.5))
    photoSp:setPosition(ccp(190, cellH/2))
    cell:addChild(photoSp, 2)

    -- 名字
    local namePos = ccp(280, cellH/2)
    local nameLb = G_addWrapLb(cell, namePos, playerVoApi:getPlayerName(), tlbSize, 110, {anchorCcp=ccp(0.5, 0.5), childNum=1, lbType="center"})

    -- 军团
    local allianceNamePos = ccp(400, cellH/2)
    local allianceNameLb = G_addWrapLb(cell, allianceNamePos, playerVoApi:getPlayerAname(), tlbSize, 110, {anchorCcp=ccp(0.5, 0.5), childNum=1, lbType="center"})

    -- 伤害值
    local damagePos = ccp(520, cellH/2)
    local hurtLb = G_addWrapLb(cell, damagePos, damageStr, tlbSize, G_getW(backsprite) - 470, {anchorCcp=ccp(0.5, 0.5), childNum=1, lbType="center"})

end

function omegaTeamMainTab2:initRankCell(cell,idx,cellH)
    local cellIndex = idx + 1
    local sx = 20
    -- 排行数据
    local data = self.todayRank[idx]
    local uid = data[1]
    local nameStr = G_getShowNameForGm(uid, data[2])
    local damage = data[5]
    local timer = data[6]
    local aName = data[7] or "" -- 军团名
    local headId = data[3] or 1 -- 头像
    local apic = data[4] -- 头像框
    local bpic = data[8] or ""
    -- local iconWidth = cellSize.height - 10
    -- local picName = playerVoApi:getPersonPhotoName(pic)

    if data == nil then
        do return end
    end


    local cellW = self.tvSize.width

    -- 背景
    local cellBkgStr = "acDE_cellBkg.png"
    local backsprite = G_addScale9Sp(cell, ccp(cellW/2, cellH), cellBkgStr, CCRect(15, 15, 1, 1), CCSizeMake(cellW, cellH - 5), {anchorCcp=ccp(0.5, 1), touchNum=1, layerNum=self.layerNum})
    if cellIndex%2 ~= 0 then
        backsprite:setOpacity(0)
    end

    local tlbSize=G_getLS(20, 16)
    -- 排名
    local rankPos = ccp(80, G_getH(backsprite)/2)
    local rankLb = G_addWrapLb(backsprite, rankPos, idx, tlbSize, 150, {anchorCcp=ccp(0.5, 0.5), childNum=1, lbType="center"})
    -- if cellIndex<=3 then
    --     local rankSp=CCSprite:createWithSpriteFrameName("top" .. cellIndex .. ".png")
    --     backsprite:addChild(rankSp)
    --     rankSp:setAnchorPoint(ccp(0.5,0.5))
    --     rankSp:setPosition(rankPos)
    --     rankSp:setScale(60/G_getW(rankSp))
    -- else
    --     local numRankStr = cellIndex
    --     rankLb = GetTTFLabelWrap(numRankStr,tlbSize,CCSizeMake(60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    --     backsprite:addChild(rankLb)
    --     rankLb:setPosition(rankPos)
    -- end

    -- 玩家头像
    local photoSp = playerVoApi:getPlayerPhotoSpGroup(headId,{apic,bpic},"Icon_BG.png",nil)
    photoSp:setScale((cellH - 10)/G_getW(photoSp))
    photoSp:setAnchorPoint(ccp(0.5, 0.5))
    photoSp:setPosition(ccp(190, G_getH(backsprite)/2))
    backsprite:addChild(photoSp, 2)

    -- 名字
    local namePos = ccp(280, G_getH(backsprite)/2)
    local nameLb = G_addWrapLb(backsprite, namePos, nameStr, tlbSize, 110, {anchorCcp=ccp(0.5, 0.5), childNum=1, lbType="center"})

    -- 军团名
    local allianceNamePos = ccp(400, G_getH(backsprite)/2)
    local allianceNameLb = G_addWrapLb(backsprite, allianceNamePos, aName, tlbSize, 110, {anchorCcp=ccp(0.5, 0.5), childNum=1, lbType="center"})

    -- 伤害值
    local damagePos = ccp(520, G_getH(backsprite)/2)
    local damageNumStr = FormatNumber(damage)
    local hurtLb = G_addWrapLb(backsprite, damagePos, damageNumStr, tlbSize, G_getW(backsprite) - 470, {anchorCcp=ccp(0.5, 0.5), childNum=1, lbType="center"})

end

function omegaTeamMainTab2:showInfo()
    local asCfg = omegaTeamVoApi:getOmegaTeamCfg()
    local tabStr = {}
    for i = 1, 4 do
        local strParam
        if i == 2 then
            strParam = {FormatNumber(omegaTeamVoApi:getRankMinDamage())}
        elseif i == 3 then
            strParam = {asCfg.bTime / 3600}
        end
        table.insert(tabStr, getlocal("omegaTeam_worldBossTabTwo_i_desc" .. i, strParam))
    end
    for k, v in pairs(asCfg.Rank) do
        local rewardStr = ""
        local rewardTb = omegaTeamVoApi:getBossRankAward(k)
        if rewardTb then
            local rewardTbSize = #rewardTb
            for kk, vv in pairs(rewardTb) do
                rewardStr = rewardStr .. vv.name .. "x" .. vv.num
                if kk ~= rewardTbSize then
                    rewardStr = rewardStr .. ", "
                end
            end
        end
        local str
        if v.rank[1] == v.rank[2] then
            str = getlocal("rank_reward_str", {v.rank[1], rewardStr})
        elseif v.rank[1] < v.rank[2] then
            str = getlocal("rank_reward_str", {v.rank[1] .. "~" .. v.rank[2], rewardStr})
        else
            str = getlocal("omegaTeam_lb13", {v.rank[1]}) .. rewardStr
        end
        table.insert(tabStr, str)
    end
    tipShowSmallDialog:showStrInfo(self.layerNum + 1, true, true, nil, getlocal("ladder_help_subtitle_1_2"), tabStr, nil, 23)
end

function omegaTeamMainTab2:refreshRank(rankData)
    if self and rankData then
        self.todayRank = rankData[1]
        self.myRankData = rankData[2]
        
        if self.tv then
            self.tv:reloadData()
        end
        
        -- self.noDataLb:setVisible(SizeOfTable(self.todayRank) <= 0)

        self:refreshMyRank()
    end
end

function omegaTeamMainTab2:refreshMyRank()
    local atkAirshipBossTs = (self.myRankData == nil or self.myRankData[3] == nil or self.myRankData[3] == 0) and base.serverTime or self.myRankData[3]
    local isToday = G_isToday(atkAirshipBossTs)
    if isToday == false then
        self.myRankData = {0, 0, base.serverTime}
    end
    if self.myRankData then
        local myRankLb = tolua.cast(self.myRankLb, "CCLabelTTF")
        local damageLb = tolua.cast(self.damageLb, "CCLabelTTF")
        if self.myRankData[1] and myRankLb then
            local rankStr = ""
            if tonumber(self.myRankData[1]) <= 0 then
                rankStr = getlocal("dimensionalWar_out_of_rank")
            elseif tonumber(self.myRankData[1]) > 100 then
                rankStr = "100+"
            else
                rankStr = tostring(self.myRankData[1])
            end
            myRankLb:setString(getlocal("shanBattle_myRank", {rankStr}))
        end
        if self.myRankData[2] and damageLb then
            damageLb:setString(getlocal("omegaTeam_lb7") .. FormatNumber(tonumber(self.myRankData[2]) or 0))
        end
    end
end

function omegaTeamMainTab2:tick()
    if self.myRankData then
        local atkAirshipBossTs = (self.myRankData == nil or self.myRankData[3] == nil or self.myRankData[3] == 0) and base.serverTime or self.myRankData[3]
        local isToday = G_isToday(atkAirshipBossTs)
        if isToday == false then
            self.myRankData = {0, 0, base.serverTime}
            self:refreshMyRank()
        end
    end

    -- local lastRefreshTime = omegaTeamVoApi:getLastRefreshTime()
    -- local refreshCD = omegaTeamVoApi:getRefreshCD()
    -- if lastRefreshTime ~= nil and (base.serverTime - lastRefreshTime) < refreshCD and self.refreshBtn then
    --     self.refreshBtn:setEnabled(false)
    -- else
    --     self.refreshBtn:setEnabled(true)
    -- end
end

function omegaTeamMainTab2:dispose()
    G_rj("public/omegaTeam/omg_rankSelf.png")

    self.tvSize = nil
    self.cellHeight = nil
    self.tv = nil
    self.myRankData = nil
    self.todayRank = nil
    self.myRankLb = nil
    self.damageLb = nil
    self.refreshBtn = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end
