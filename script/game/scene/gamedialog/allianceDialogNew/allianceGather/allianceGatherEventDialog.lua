-- 火焰岛 军团集结 集结事件列表
allianceGatherEventDialog=commonDialog:new()

function allianceGatherEventDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
   
    return nc
end

function allianceGatherEventDialog:initTableView()

    self.panelLineBg:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-40,self.bgLayer:getContentSize().height-120))
    self.panelLineBg:setAnchorPoint(ccp(0.5,0))
    self.panelLineBg:setPosition(self.bgLayer:getContentSize().width/2,25)

    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("allianceHeaderBg.png",CCRect(60, 20, 1, 1),function()end)
    backSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-70, 50))
    backSprie:setAnchorPoint(ccp(0.5,1))
    backSprie:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-100))
    self.bgLayer:addChild(backSprie)

    local timeLb=GetTTFLabel(getlocal("alliance_event_time"),G_getLS(20,16))
    timeLb:setPosition(110-40,backSprie:getContentSize().height/2)
    timeLb:setAnchorPoint(ccp(0.5,0.5))
    timeLb:setColor(G_subTitleColor)
    backSprie:addChild(timeLb)

    local eventLb=GetTTFLabel(getlocal("alliance_event_event"),G_getLS(20,16))
    eventLb:setPosition(390-30,backSprie:getContentSize().height/2)
    eventLb:setAnchorPoint(ccp(0.5,0.5))
    eventLb:setColor(G_subTitleColor)
    backSprie:addChild(eventLb)

    self.cellWidth = self.bgLayer:getContentSize().width-50
    self.eventList = fireLandVoApi:getEventList()
    self.eventNum = SizeOfTable(self.eventList)
    -- 整理出文字与高度
    self:formatData()

    local function callBack3(...)
        return self:eventHandler3(...)
    end
    local hd3= LuaEventHandler:createHandler(callBack3)
    self.tv=LuaCCTableView:createWithEventHandler(hd3,CCSizeMake(self.cellWidth,G_VisibleSizeHeight-185),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(25,30))
    self.bgLayer:addChild(self.tv,2)
    self.tv:setMaxDisToBottomOrTop(120)

    local noEventLabel=GetTTFLabel(getlocal("noEventDesc"),G_t4)
    noEventLabel:setAnchorPoint(ccp(0.5,0.5))
    noEventLabel:setPosition(self.bgLayer:getContentSize().width/2,G_VisibleSizeHeight/2)
    self.bgLayer:addChild(noEventLabel,1)
    if self.eventNum>0 then
        noEventLabel:setVisible(false)
    end
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function allianceGatherEventDialog:eventHandler3(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.eventNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth,self.cellHeight[idx+1])
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellData = self.dataList[idx+1]

        local timeStr = G_getDataTimeStr(cellData.time)
        local timeLabel = GetTTFLabel(timeStr,20)
        timeLabel:setAnchorPoint(ccp(0.5,0.5))
        timeLabel:setPosition(ccp(85,self.cellHeight[idx+1]/2))
        cell:addChild(timeLabel)

        local textLabel = GetTTFLabelWrap(cellData.text,G_getLS(20,16),CCSizeMake(360,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        textLabel:setAnchorPoint(ccp(0.5,0.5))
        textLabel:setPosition(ccp(380,self.cellHeight[idx+1]/2))
        cell:addChild(textLabel)

        if cellData.isSelf==true then
            timeLabel:setColor(G_ownedColor)
            textLabel:setColor(G_ownedColor)
        end

        local lineSp=CCSprite:createWithSpriteFrameName("rewardPanelLine2.png")
        lineSp:setAnchorPoint(ccp(0.5,0.5))
        lineSp:setPosition(ccp(self.bgLayer:getContentSize().width/2-30,0))
        cell:addChild(lineSp)

        return cell
    elseif fn=="ccTouchBegan" then
           return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then    
    elseif fn=="ccScrollEnable" then
    end
end

function allianceGatherEventDialog:formatData()
    self.dataList = {}
    self.cellHeight = {}
    for k,v in pairs(self.eventList) do
        local vo = {}
        vo.time = v[3]
        local posX = v[5] and v[5][1] or 0
        local posY = v[5] and v[5][2] or 0
        local memStr = ""
        if v[6] then
            for kk,vv in pairs(v[6]) do
                if kk>1 then
                    memStr = memStr .. vv
                    if kk < #(v[6]) then
                        memStr = memStr .. ","
                    end
                    if G_checkIsSameString(vv,playerVoApi:getPlayerName())==true then
                        vo.isSelf = true
                    end
                end
            end
        end
        vo.text = getlocal("fireLand_aGather_event"..v[1],{v[4],posX,posY,memStr})
        if v[2]==playerVoApi:getUid() then
            vo.isSelf = true
        end
        table.insert(self.dataList,vo)
        local lb = GetTTFLabelWrap(vo.text,G_getLS(20,16),CCSizeMake(300,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        table.insert(self.cellHeight,lb:getContentSize().height+25)
    end
end

function allianceGatherEventDialog:showCompleted()
    G_hideAllCommonDialog(self)
end

function allianceGatherEventDialog:dispose()
    G_displayAllCommonDialog()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
end




