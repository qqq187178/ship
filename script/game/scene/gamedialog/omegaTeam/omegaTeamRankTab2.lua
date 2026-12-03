-- 上周伤害伤害排行数据
omegaTeamRankTab2 = {}

function omegaTeamRankTab2:new(parentLayer)
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    self.parentLayer = parentLayer
    if parentLayer then
        self.layerNum = parentLayer.layerNum
    end
    return nc
end

function omegaTeamRankTab2:init()
    self.bgLayer = CCLayer:create()
    self:initUI()
    local function callback(data) -- 获取排行数据
        self:refreshRank(data.shiprank)
    end

    local rankData = omegaTeamVoApi:getLastWeekRankData() or {}
    local rankNum = omegaTeamVoApi:getLastWeekRankNum() or 0
    local hurtvalue = omegaTeamVoApi:getLastWeekHurtValue() or 0

    local dataTb = {
        shiprank={
            rankData,
            {rankNum, hurtvalue, base.serverTime}
        }
    }
    callback(dataTb)
    return self.bgLayer
end

function omegaTeamRankTab2:initUI()
    local tvBg = G_addScale9Sp(self.bgLayer, ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 155), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight - 155), {anchorCcp=ccp(0.5, 1), childNum=1, opacity=0})

    -- 标题（排名、头像、姓名、军团、伤害值）
    local titleBg = G_addScale9Sp(tvBg, ccp(G_getW(tvBg)/2, G_getH(tvBg) - 5), "acDE_cellBkg.png", CCRect(15, 15, 1, 1), CCSizeMake(G_SW, 50), {anchorCcp=ccp(0.5, 1)})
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

end

function omegaTeamRankTab2:eventHandler(handler, fn, idx, cel)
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

function omegaTeamRankTab2:initSelfRankCell(cell,idx,cellH)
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

function omegaTeamRankTab2:initRankCell(cell,idx,cellH)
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

function omegaTeamRankTab2:refreshRank(rankData)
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

function omegaTeamRankTab2:refreshMyRank()
    local atkAirshipBossTs = (self.myRankData == nil or self.myRankData[3] == nil or self.myRankData[3] == 0) and base.serverTime or self.myRankData[3]
    local isToday = G_isToday(atkAirshipBossTs)
    if isToday == false then

    end
end

function omegaTeamRankTab2:tick()
    if self.myRankData then
        local atkAirshipBossTs = (self.myRankData == nil or self.myRankData[3] == nil or self.myRankData[3] == 0) and base.serverTime or self.myRankData[3]
        local isToday = G_isToday(atkAirshipBossTs)
        if isToday == false then
            self.myRankData = {0, 0, base.serverTime}
            self:refreshMyRank()
        end
    end

end

function omegaTeamRankTab2:dispose()
    G_rj("public/omegaTeam/omg_rankSelf.png")
    -- self.noDataLb = nil
    self.tvSize = nil
    self.cellHeight = nil
    self.tv = nil
    self.myRankData = nil
    self.todayRank = nil
    self.myRankLb = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end
