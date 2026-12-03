greatRouteRankDialogTab1={}

function greatRouteRankDialogTab1:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
        
    return nc
end

function greatRouteRankDialogTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self:initTableView()
    return self.bgLayer
end

--设置对话框里的tableView
function greatRouteRankDialogTab1:initTableView()

    self.showData = greatRouteVoApi:getRankList(1)
    self.tvNum = #self.showData + 1

    self.myRank = "100+"
    for k,v in pairs(self.showData) do
        if tostring(v[1])==tostring(playerVoApi:getPlayerAid()) and tostring(v[2])==tostring(base.curZoneID) then
            self.myRank = k
            do break end
        end
    end

    local posXTb = {35,120,270,400,520}
    local widthTb = {50,120,180,120,120}
    local strTb = {getlocal("rank"),getlocal("serverwar_server_name"),getlocal("ac_wsjkh_tab3_lb1"),getlocal("city_info_power"),getlocal("greatRoute_eventAddPoint2")}
    for k,v in pairs(strTb) do
        local strLb  = GetTTFLabelWrap(v,G_getLS(20,16),CCSizeMake(widthTb[k],0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        strLb:setAnchorPoint(ccp(0.5,0.5))
        strLb:setPosition(25+posXTb[k],G_VisibleSizeHeight-195)
        strLb:setColor(G_subTitleColor)
        self.bgLayer:addChild(strLb,1)
    end

    self.tvBgWidth = G_VisibleSizeWidth-50
    self.cellHeight = 70
    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd=LuaEventHandler:createHandler(tvCallBack)
    self.listTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.tvBgWidth,G_VisibleSizeHeight-250),nil)
    self.listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.listTv:setPosition(ccp(25,30))
    self.bgLayer:addChild(self.listTv)
    self.listTv:setMaxDisToBottomOrTop(80)

    self.noNumLb = GetTTFLabelWrap(getlocal("serverWarLocal_noData"),25,CCSizeMake(G_VisibleSizeWidth-80,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.noNumLb:setAnchorPoint(ccp(0.5,0.5))
    self.noNumLb:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
    self.bgLayer:addChild(self.noNumLb,1)
    if self.tvNum>0 then
        self.noNumLb:setVisible(false)
    end
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function greatRouteRankDialogTab1:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.tvBgWidth,self.cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local backSprie
        if idx==0 then
            backSprie =CCSprite:createWithSpriteFrameName("newRank1ItemBg.png")
        else
            backSprie = CCSprite:createWithSpriteFrameName("newRankItemBg.png")
        end
        backSprie:setAnchorPoint(ccp(0.5,0.5))
        backSprie:setPosition(ccp(self.tvBgWidth/2,self.cellHeight/2))
        cell:addChild(backSprie,1)

        local bgWidth = backSprie:getContentSize().width
        local bgHeight = backSprie:getContentSize().height

        local posXTb = {35,120,270,400,520}
        local widthTb = {50,120,180,120,120}
        
        local cellData = nil
        local rankIdx = idx
        if idx==0 then
            rankIdx = self.myRank
            if type(rankIdx)=="number" then
                cellData = self.showData[rankIdx]
            else
                cellData = {}
                cellData[2] = base.curZoneID
                cellData[4] = playerVoApi:getPlayerAname()
                cellData[5] = allianceVoApi:getSelfAlliance().fight
                cellData[6] = greatRouteVoApi:getAlliancePoint()
            end
        else
            cellData = self.showData[idx]
        end
        if cellData then
            local serverId = "S"..cellData[2]
            local nameStr = cellData[4]
            local totalFight = FormatNumber(cellData[5])
            local totalPoint = FormatNumber(cellData[6])
            local strTb = {rankIdx,serverId,nameStr,totalFight,totalPoint}
            for k,v in pairs(strTb) do
                local strLb  = GetTTFLabelWrap(v,G_getLS(20,16),CCSizeMake(widthTb[k],0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                strLb:setAnchorPoint(ccp(0.5,0.5))
                strLb:setPosition(posXTb[k],bgHeight/2)
                backSprie:addChild(strLb,1)
            end
        end

        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    end
end

function greatRouteRankDialogTab1:dispose()

    self.bgLayer:removeFromParentAndCleanup(true)
    self.bgLayer = nil

    self = nil
end