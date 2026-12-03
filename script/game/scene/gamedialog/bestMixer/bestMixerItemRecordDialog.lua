-- 珍品记录
bestMixerItemRecordDialog=commonDialog:new()

function bestMixerItemRecordDialog:new(callBack)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.showData = {}
    nc.listTv = nil
    nc.tvNum = 0

    return nc
end

function bestMixerItemRecordDialog:resetTab()
    
    self.panelLineBg:setAnchorPoint(ccp(0.5,1))
    self.panelLineBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-90)
    self.panelLineBg:setContentSize(CCSizeMake(self.panelLineBg:getContentSize().width,G_VisibleSizeHeight-120))

end

--设置对话框里的tableView
function bestMixerItemRecordDialog:initTableView()

    local posXTb = {75,370}
    local widthTb = {120,400}
    local strTb = {getlocal("alliance_event_time"),getlocal("alliance_event_event")}
    for k,v in pairs(strTb) do
        local strLb  = GetTTFLabelWrap(v,G_t4,CCSizeMake(widthTb[k],0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        strLb:setAnchorPoint(ccp(0.5,0.5))
        strLb:setPosition(25+posXTb[k],G_VisibleSizeHeight-115)
        self.bgLayer:addChild(strLb,1)
    end

    local lineSp=LuaCCScale9Sprite:createWithSpriteFrameName("new_small_line.png",CCRect(9,0,2,2),function()end)
    lineSp:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,lineSp:getContentSize().height))
    lineSp:setAnchorPoint(ccp(0.5,0.5))
    lineSp:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-140)
    self.bgLayer:addChild(lineSp)

    self.tvBgWidth = G_VisibleSizeWidth-50
    self.cellHeight = 70
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
        self.cellHeight = 105
    end
    self.showData = bestMixerVoApi:getItemRecordList()
    self.tvNum = SizeOfTable(self.showData)

    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd=LuaEventHandler:createHandler(tvCallBack)
    self.listTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.tvBgWidth,G_VisibleSizeHeight-180),nil)
    self.listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.listTv:setPosition(ccp(25,35))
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
function bestMixerItemRecordDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.tvBgWidth,self.cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellData = self.showData[idx+1]

        local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(4,4,2,2),function()end)
        backSprie:setContentSize(CCSizeMake(self.tvBgWidth,self.cellHeight))
        backSprie:setAnchorPoint(ccp(0,0))
        backSprie:setPosition(0,0)
        backSprie:setOpacity(0)
        cell:addChild(backSprie)

        local bgWidth = backSprie:getContentSize().width
        local bgHeight = backSprie:getContentSize().height

        local posXTb = {75,370}
        local widthTb = {120,400}
        local leftFlag = {kCCTextAlignmentCenter,kCCTextAlignmentLeft}
        local strTb = {G_getDateStr(cellData.time,true,false),cellData.desc}
        for k,v in pairs(strTb) do
            local strLb  = GetTTFLabelWrap(v,G_t11,CCSizeMake(widthTb[k],0),leftFlag[k],kCCVerticalTextAlignmentCenter)
            strLb:setAnchorPoint(ccp(0.5,0.5))
            strLb:setPosition(posXTb[k],bgHeight/2)
            backSprie:addChild(strLb,1)
        end

        local lineSp=LuaCCScale9Sprite:createWithSpriteFrameName("new_small_line.png",CCRect(9,0,2,2),function()end)
        lineSp:setContentSize(CCSizeMake(backSprie:getContentSize().width-10,lineSp:getContentSize().height))
        lineSp:setAnchorPoint(ccp(0.5,0.5))
        lineSp:setPosition(backSprie:getContentSize().width/2,0)
        backSprie:addChild(lineSp)

        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    end
end

-- function bestMixerItemRecordDialog:showCompleted()
--     G_hideAllCommonDialog(self)
-- end

function bestMixerItemRecordDialog:dispose()

    self.bgLayer:removeFromParentAndCleanup(true)
    self.bgLayer = nil

    self = nil    

    -- G_displayAllCommonDialog()
end