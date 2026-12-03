championshipWarRankTwoDialog = {}

function championshipWarRankTwoDialog:new(listData, layerNum)
    local nc = {
        listData = listData,
        layerNum = layerNum,
        cellHeight = 70
    }
    setmetatable(nc, self)
    self.__index = self
    return nc
end

function championshipWarRankTwoDialog:init()
    self.bgLayer = CCLayer:create()
    self:initUI()
    return self.bgLayer
end

function championshipWarRankTwoDialog:initUI()
    local fontSize = 24

    local timeLb = GetTTFLabelWrap(getlocal("championshipWar_checkpointRank_refreshRate"), G_t15, CCSizeMake(G_VisibleSizeWidth - 40, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentBottom)
    timeLb:setAnchorPoint(ccp(0.5, 0))
    timeLb:setPosition(G_VisibleSizeWidth/ 2, 30)
    self.bgLayer:addChild(timeLb)

    local function onTouchInfo()
        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local tabStr = {}
        local textFormatTb = {}
        local warCfg = championshipWarVoApi:getWarCfg()
        for k, v in pairs(warCfg.stageNumBuff) do
            table.insert(tabStr, getlocal("championshipWar_rank_rule1", {v.stageNum, v.first}))
            table.insert(textFormatTb, {richFlag = true})--richColor = {nil, G_ColorYellowPro, nil, G_ColorYellowPro, nil}
        end
        local titleStr = getlocal("activity_baseLeveling_ruleTitle")
        require "luascript/script/game/scene/gamedialog/tipShowSmallDialog"
        tipShowSmallDialog:showStrInfo(self.layerNum + 1, true, true, nil, titleStr, tabStr, nil, 25, textFormatTb)
    end
    local infoBtn = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png", onTouchInfo)
    local infoMenu = CCMenu:createWithItem(infoBtn)
    infoMenu:setPosition(ccp(G_VisibleSizeWidth - 25 - infoBtn:getContentSize().width / 2, G_VisibleSizeHeight - 200))
    infoMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    self.bgLayer:addChild(infoMenu)

    local maxStageNum, maxFirst = championshipWarVoApi:getAllianceStageNum(), championshipWarVoApi:getFirst()
    local str = getlocal("championshipWar_checkpointRank_desc", {maxStageNum, maxFirst})
    local lbW = G_VisibleSizeWidth - infoBtn:getContentSize().width - 60
    local descLb, lbHeight = G_getRichTextLabel(str, nil, fontSize, lbW, kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop,nil,true)
    descLb:setAnchorPoint(ccp(0, 1))
    descLb:setPosition(20, infoMenu:getPositionY()+lbHeight/2)
    self.bgLayer:addChild(descLb)

    local tvBgY = timeLb:getPositionY() + timeLb:getContentSize().height + 20
    local tvBg = LuaCCScale9Sprite:createWithSpriteFrameName("panelLineBg.png",CCRect(168, 86, 10, 10), function()end)
    tvBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 40, infoMenu:getPositionY() - 40 - tvBgY))
    tvBg:setAnchorPoint(ccp(0.5, 0))
    tvBg:setPosition(G_VisibleSizeWidth / 2, tvBgY)
    self.bgLayer:addChild(tvBg)

    local lb1 = GetTTFLabel(getlocal("rank"), G_t4)
    local lb2 = GetTTFLabel(getlocal("RankScene_name"), G_t4)
    local lb3 = GetTTFLabel(getlocal("championshipWar_checkpointRank_starNum"), G_t4)
    lb1:setPosition(tvBg:getContentSize().width * 0.1, tvBg:getContentSize().height - 30)
    lb2:setPosition(tvBg:getContentSize().width * 0.4, tvBg:getContentSize().height - 30)
    lb3:setPosition(tvBg:getContentSize().width * 0.8, tvBg:getContentSize().height - 30)
    tvBg:addChild(lb1)
    tvBg:addChild(lb2)
    tvBg:addChild(lb3)
    local lineSp = LuaCCScale9Sprite:createWithSpriteFrameName("new_small_line.png",CCRect(9,0,2,2),function()end)
    lineSp:setContentSize(CCSizeMake(tvBg:getContentSize().width,lineSp:getContentSize().height))
    lineSp:setAnchorPoint(ccp(0,0))
    lineSp:setPosition(ccp(0,tvBg:getContentSize().height - 60))
    tvBg:addChild(lineSp)
    
    self.cellNum = self.listData and SizeOfTable(self.listData) or 0
    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(tvCallBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(tvBg:getContentSize().width, lineSp:getPositionY() - 3), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setMaxDisToBottomOrTop(100)
    self.tv:setPosition(0, 3)
    tvBg:addChild(self.tv)
    
    if self.cellNum == 0 then
        local noDataLb = GetTTFLabelWrap(getlocal("serverWarLocal_noData"), G_t5, CCSizeMake(tvBg:getContentSize().width - 10, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
        noDataLb:setPosition(tvBg:getContentSize().width / 2, tvBg:getContentSize().height / 2)
        -- noDataLb:setColor(G_ColorYellowPro)
        tvBg:addChild(noDataLb)
    end
end

function championshipWarRankTwoDialog:eventHandler(handler, fn, index, cel)
    if fn == "numberOfCellsInTableView" then
        return self.cellNum
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(G_VisibleSizeWidth - 40, self.cellHeight)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        local cellW, cellH = G_VisibleSizeWidth - 40, self.cellHeight

        local data = self.listData[index + 1]
        local name = data[2] or ""
        local checkpointNum = data[3] or 0
        local starNum = data[4] or 0
        
        local nameLb = GetTTFLabel(name, 24)
        local starLb = GetTTFLabel(getlocal("championshipWar_scoreDesc", {checkpointNum, starNum}), 24)
        nameLb:setPosition(cellW * 0.4, cellH / 2)
        starLb:setPosition(cellW * 0.8, cellH / 2)
        cell:addChild(nameLb)
        cell:addChild(starLb)

        local rankSp
        if index==0 then
            rankSp=CCSprite:createWithSpriteFrameName("top1.png")
        elseif index==1 then
            rankSp=CCSprite:createWithSpriteFrameName("top2.png")
        elseif index==2 then
            rankSp=CCSprite:createWithSpriteFrameName("top3.png")
        end
        if rankSp then
            rankSp:setPosition(ccp(cellW * 0.1, cellH / 2))
            cell:addChild(rankSp)
        else
            local rankLb = GetTTFLabel(tostring(index + 1), G_t5)
            rankLb:setPosition(cellW * 0.1, cellH / 2)
            cell:addChild(rankLb)
        end

        local starSp = CCSprite:createWithSpriteFrameName("champ_juan.png")
        starSp:setScale((starLb:getContentSize().height + 10) / starSp:getContentSize().height)
        starSp:setPosition(starLb:getPositionX() + starLb:getContentSize().width / 2 + starSp:getContentSize().width * starSp:getScale() / 2, starLb:getPositionY())
        cell:addChild(starSp)

        local lineSp = LuaCCScale9Sprite:createWithSpriteFrameName("new_small_line.png",CCRect(9,0,2,2),function()end)
        lineSp:setContentSize(CCSizeMake(cellW,lineSp:getContentSize().height))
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

function championshipWarRankTwoDialog:dispose()
    self.listData = nil
    self.layerNum = nil
    self.cellHeight = nil
    self = nil
end
