--军团锦标赛赛季本次军团排名
championshipWarAllianceRankDialog = commonDialog:new()

function championshipWarAllianceRankDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    return nc
end

function championshipWarAllianceRankDialog:initTableView()    
    local rankList = championshipWarVoApi:getAllianceWarRankList()
    local cellNum = SizeOfTable(rankList)
    if cellNum > 0 then
        local function sort(a, b)
            if a and b and a[6] and b[6] and tonumber(a[6]) < tonumber(b[6]) then
                return true
            end
            return false
        end
        table.sort(rankList, sort)
    end
    local grade = championshipWarVoApi:getCurrentSeasonGrade()
    
    --联赛阶层
    local statusBg = CCSprite:createWithSpriteFrameName("champ_titleBg2.png")
    statusBg:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - statusBg:getContentSize().height / 2 - 92)
    self.bgLayer:addChild(statusBg)
    
    local gradeLb = GetTTFLabelWrap(getlocal("championshipWar_grade", {grade}), G_t21, CCSizeMake(G_VisibleSizeWidth - 180, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter, "Helvetica-bold", true)
    gradeLb:setPosition(getCenterPoint(statusBg))
    statusBg:addChild(gradeLb)

    local bgPosY = statusBg:getPositionY() - statusBg:getContentSize().height / 2 - 15
    local tvWidth, cellHeight = G_VisibleSizeWidth-40, 60

    self.panelLineBg:setAnchorPoint(ccp(0.5, 0))
    self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-40, bgPosY - 25))
    self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2, 25))
    
    bgPosY = bgPosY - cellHeight*0.5

    local titleCfg = {getlocal("rank"), getlocal("serverwar_point"), getlocal("alliance_list_scene_alliance_name"), getlocal("championshipWar_total_fight")}
    local rankFontWidthTb = {100, 100, 150, 250}
    local rankPosTb = {}
    local posX = 0
    for k, v in pairs(titleCfg) do
        local strLb = GetTTFLabelWrap(v, G_t4, CCSizeMake(rankFontWidthTb[k], 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
        self.bgLayer:addChild(strLb)
        
        rankPosTb[k] = posX + rankFontWidthTb[k] * 0.5
        strLb:setPosition(20 + rankPosTb[k], bgPosY)
        
        posX = posX + rankFontWidthTb[k]
    end
    
    bgPosY = bgPosY - cellHeight*0.5

    local lineSp = LuaCCScale9Sprite:createWithSpriteFrameName("new_small_line.png",CCRect(9,0,2,2),function()end)
    lineSp:setContentSize(CCSizeMake(tvWidth,lineSp:getContentSize().height))
    lineSp:setAnchorPoint(ccp(0.5,0))
    lineSp:setPosition(ccp(G_VisibleSizeWidth/2,bgPosY))
    self.bgLayer:addChild(lineSp)

    local function eventHandler(handler, fn, idx, cel)
        if fn == "numberOfCellsInTableView" then
            return cellNum
        elseif fn == "tableCellSizeForIndex" then
            return CCSizeMake(tvWidth, cellHeight)
        elseif fn == "tableCellAtIndex" then
            local cell = CCTableViewCell:new()
            cell:autorelease()
            local item = rankList[idx + 1]
            local rank = item[6] or 0
            local name = item[3] or ""
            local point = item[4] or 0
            local fight = FormatNumber(item[5] or 0)
            
            local showTb = {point, name, fight}

            local rankSp
            if rank==1 then
                rankSp=CCSprite:createWithSpriteFrameName("top1.png")
            elseif rank==2 then
                rankSp=CCSprite:createWithSpriteFrameName("top2.png")
            elseif rank==3 then
                rankSp=CCSprite:createWithSpriteFrameName("top3.png")
            end
            if rankSp then
                rankSp:setPosition(ccp(rankPosTb[1], cellHeight / 2))
                cell:addChild(rankSp)
            else
                local rankLb = GetTTFLabel(tostring(idx + 1), G_t5)
                rankLb:setPosition(rankPosTb[1], cellHeight / 2)
                cell:addChild(rankLb)
            end
            
            for k, v in pairs(showTb) do
                local strLb = GetTTFLabelWrap(v, G_t5, CCSizeMake(rankFontWidthTb[k], 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
                strLb:setPosition(rankPosTb[k+1], cellHeight / 2)
                cell:addChild(strLb)
            end
            local lineSp = LuaCCScale9Sprite:createWithSpriteFrameName("new_small_line.png",CCRect(9,0,2,2),function()end)
            lineSp:setContentSize(CCSizeMake(tvWidth,lineSp:getContentSize().height))
            lineSp:setAnchorPoint(ccp(0,0))
            lineSp:setPosition(ccp(0,0))
            cell:addChild(lineSp)
            return cell
        elseif fn == "ccTouchBegan" then
            return true
        elseif fn == "ccTouchMoved" then
        elseif fn == "ccTouchEnded" then
        end
    end
    local hd = LuaEventHandler:createHandler(eventHandler)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(tvWidth, bgPosY - 30), nil)
    self.tv:setPosition((G_VisibleSizeWidth - tvWidth) / 2, 30)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv, 2)
end

function championshipWarAllianceRankDialog:dispose()
    
end
