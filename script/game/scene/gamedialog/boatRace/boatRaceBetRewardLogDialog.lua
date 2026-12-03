boatRaceBetRewardLogDialog=commonDialog:new()

function boatRaceBetRewardLogDialog:new(logData)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.showData = logData
    nc.listTv = nil
    nc.tvNum = 0

    return nc
end

--设置对话框里的tableView
function boatRaceBetRewardLogDialog:initTableView()

    if self.allTabs then
        for k,v in pairs(self.allTabs) do
            v:removeFromParentAndCleanup(true)
            self.allTabs[k] = nil
        end
    end
    
    self.tvNum = SizeOfTable(self.showData)

    self.tvBgWidth = G_VisibleSizeWidth-50
    self.cellHeight = 160
    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd=LuaEventHandler:createHandler(tvCallBack)
    local tvHeight = G_VisibleSizeHeight-110-80
    self.listTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.tvBgWidth,tvHeight),nil)
    self.listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.listTv:setPosition(ccp(25,80))
    self.bgLayer:addChild(self.listTv)
    self.listTv:setMaxDisToBottomOrTop(80)

    self.panelLineBg:setAnchorPoint(ccp(0.5,0))
    self.panelLineBg:setPosition(G_VisibleSizeWidth/2,75)
    self.panelLineBg:setContentSize(CCSizeMake(self.panelLineBg:getContentSize().width,tvHeight+15))

    self.noNumLb = GetTTFLabelWrap(getlocal("serverWarLocal_noData"),25,CCSizeMake(G_VisibleSizeWidth-80,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.noNumLb:setAnchorPoint(ccp(0.5,0.5))
    self.noNumLb:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
    self.noNumLb:setColor(G_subTitleColor)
    self.bgLayer:addChild(self.noNumLb,1)
    if self.tvNum>0 then
        self.noNumLb:setVisible(false)
    end

    local limitLb=GetTTFLabelWrap(getlocal("allianceWar2_limitNumLog",{10}),G_t4,CCSizeMake(G_VisibleSizeWidth-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    limitLb:setAnchorPoint(ccp(0.5,0.5))
    limitLb:setPosition(G_VisibleSizeWidth/2,40)
    self.bgLayer:addChild(limitLb)
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function boatRaceBetRewardLogDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.tvBgWidth,self.cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellData = self.showData[idx+1]
        if cellData then

            local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("serverCompete_cell_other.png",CCRect(45, 45, 10, 10),function()end)
            backSprie:setContentSize(CCSizeMake(self.tvBgWidth,self.cellHeight-8))
            backSprie:setAnchorPoint(ccp(0,0))
            backSprie:setPosition(0,4)
            backSprie:setTouchPriority(-(self.layerNum-1)*20-3)
            cell:addChild(backSprie)

            local bgWidth = backSprie:getContentSize().width
            local bgHeight = backSprie:getContentSize().height

            local headerBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("boatRace_cellHeaderBg.png",CCRect(16, 20, 2, 2),function()end)
            headerBgSp:setContentSize(CCSizeMake(bgWidth,35))
            headerBgSp:setAnchorPoint(ccp(0,1))
            headerBgSp:setPosition(0,bgHeight)
            backSprie:addChild(headerBgSp)

            local raceId = cellData[1] -- 场次id
            local boatId = cellData[2] -- 下注船id
            local betNum = cellData[3] -- 下注数量
            local coinNum = cellData[4] -- 获得兑换币数量
            local luckyVal = cellData[5] -- 幸运值
            local oddsVal = cellData[6] -- 赔率
            local speedUpTimes = cellData[7] -- 加速的次数
            local troubleTimes = cellData[8] -- 捣乱次数
            local winFlag = cellData[9]==boatId and 1 or 2 -- 胜负

            local titleBgPic = "boatRace_resultSuccess.png"
            if winFlag~=1 then
                titleBgPic = "boatRace_resultLose.png"
            end
            local titleBgSp = CCSprite:createWithSpriteFrameName(titleBgPic)
            titleBgSp:setAnchorPoint(ccp(0,1))
            titleBgSp:setPosition(0,bgHeight)
            backSprie:addChild(titleBgSp)

            local boatIdLb=GetTTFLabel("0"..boatId,30)
            boatIdLb:setAnchorPoint(ccp(0.5,0.5))
            boatIdLb:setPosition(41,titleBgSp:getContentSize().height-36)
            titleBgSp:addChild(boatIdLb)

            local dateStr = math.floor(raceId/100000).."."..math.floor((raceId%100000)/1000).."."..math.floor((raceId%1000)/10)
            local dateLb = GetTTFLabel(dateStr,18)
            dateLb:setAnchorPoint(ccp(0,0.5))
            dateLb:setPosition(titleBgSp:getContentSize().width+5,headerBgSp:getContentSize().height/2)
            headerBgSp:addChild(dateLb)

            local raceIdxLb = GetTTFLabel(getlocal("world_war_battle_num_"..(raceId%10)),18)
            raceIdxLb:setAnchorPoint(ccp(0,0.5))
            raceIdxLb:setPosition(dateLb:getPositionX()+dateLb:getContentSize().width+10,headerBgSp:getContentSize().height/2)
            headerBgSp:addChild(raceIdxLb)

            local winLb = GetTTFLabelWrap(getlocal("oceanExpedition_battle_result_"..winFlag),G_getLS(25,20),CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            winLb:setAnchorPoint(ccp(1,0.5))
            winLb:setPosition(bgWidth-5,bgHeight-17)
            backSprie:addChild(winLb)
            if winFlag==1 then
                winLb:setColor(G_subTitleColor)
            else
                winLb:setColor(G_ColorRedFlower)
            end

            local betNumLb = GetTTFLabel(getlocal("boatRace_bet")..FormatNumber(betNum),G_getLS(22,16))
            betNumLb:setAnchorPoint(ccp(0,1))
            betNumLb:setPosition(dateLb:getPositionX()-30,headerBgSp:getPositionY()-headerBgSp:getContentSize().height-15)
            backSprie:addChild(betNumLb)
            
            local iconHeight = 50
            local iconSp1 = CCSprite:createWithSpriteFrameName("boatRaceShopIcon.png")
            iconSp1:setAnchorPoint(ccp(0,0.5))
            iconSp1:setPosition(betNumLb:getPositionX()+betNumLb:getContentSize().width,betNumLb:getPositionY()-betNumLb:getContentSize().height/2)
            iconSp1:setScale(iconHeight/iconSp1:getContentSize().height)
            backSprie:addChild(iconSp1)

            local coinNumLb = GetTTFLabel(getlocal("huode")..FormatNumber(coinNum),G_getLS(22,16))
            coinNumLb:setAnchorPoint(ccp(0,1))
            coinNumLb:setPosition(betNumLb:getPositionX(),betNumLb:getPositionY()-iconHeight)
            backSprie:addChild(coinNumLb)

            local iconSp2 = CCSprite:createWithSpriteFrameName("boatRaceCoinIcon.png")
            iconSp2:setAnchorPoint(ccp(0,0.5))
            iconSp2:setPosition(coinNumLb:getPositionX()+coinNumLb:getContentSize().width,coinNumLb:getPositionY()-coinNumLb:getContentSize().height/2)
            iconSp2:setScale(iconHeight/iconSp2:getContentSize().height)
            backSprie:addChild(iconSp2)

            local luckyFontLb = GetTTFLabelWrap(getlocal("boatRace_luckyNum")..luckyVal,G_getLS(22,16),CCSizeMake(120,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            luckyFontLb:setAnchorPoint(ccp(0,0.5))
            luckyFontLb:setPosition(bgWidth/2-5,betNumLb:getPositionY()-betNumLb:getContentSize().height/2)
            luckyFontLb:setColor(G_PropertyColor23)
            backSprie:addChild(luckyFontLb)

            local oddsFontLb = GetTTFLabelWrap(getlocal("boatRace_Odds")..oddsVal,G_getLS(22,16),CCSizeMake(120,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            oddsFontLb:setAnchorPoint(ccp(0,0.5))
            oddsFontLb:setPosition(luckyFontLb:getPositionX(),coinNumLb:getPositionY()-coinNumLb:getContentSize().height/2)
            oddsFontLb:setColor(G_ColorEquipGreen)
            backSprie:addChild(oddsFontLb)

            local lastRaceSpeedTimesLb = GetTTFLabelWrap(getlocal("boatRace_lastSpeedUpTimes",{speedUpTimes}),G_getLS(22,16),CCSizeMake(150,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            lastRaceSpeedTimesLb:setAnchorPoint(ccp(1,0.5))
            lastRaceSpeedTimesLb:setPosition(bgWidth-5,luckyFontLb:getPositionY())
            backSprie:addChild(lastRaceSpeedTimesLb)

            local lastRaceTroubleTimesLb = GetTTFLabelWrap(getlocal("boatRace_lastTroubleTimes",{troubleTimes}),G_getLS(22,16),CCSizeMake(150,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            lastRaceTroubleTimesLb:setAnchorPoint(ccp(1,0.5))
            lastRaceTroubleTimesLb:setPosition(lastRaceSpeedTimesLb:getPositionX(),oddsFontLb:getPositionY())
            backSprie:addChild(lastRaceTroubleTimesLb)

        end
        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    end
end

function boatRaceBetRewardLogDialog:dispose()

    self.bgLayer:removeFromParentAndCleanup(true)
    self.bgLayer = nil

    self = nil   

end
