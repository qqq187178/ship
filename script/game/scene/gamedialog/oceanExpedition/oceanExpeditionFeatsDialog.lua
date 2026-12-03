oceanExpeditionFeatsDialog=commonDialog:new()

function oceanExpeditionFeatsDialog:new(layerNum)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dataList = {}
    nc.showData = {}
    nc.listTv = nil
    nc.tvNum = 0

    return nc
end

--设置或修改每个Tab页签
function oceanExpeditionFeatsDialog:resetTab()
    local index=0
    local posTb
    if(#self.allTabs==2)then
        posTb={self.allTabs[1]:getContentSize().width/2+20,self.allTabs[1]:getContentSize().width/2+24+self.allTabs[1]:getContentSize().width}
    elseif(#self.allTabs==3)then
        posTb={119,320,521}
    end
    for k,v in pairs(self.allTabs) do
        local  tabBtnItem=v
        tabBtnItem:setPosition(posTb[k],self.bgSize.height-tabBtnItem:getContentSize().height/2-88)
        if index==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        index=index+1
    end
end

function oceanExpeditionFeatsDialog:tabClick(idx)
    PlayEffect(audioCfg.mouseClick)
    for k,v in pairs(self.allTabs) do
        if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
        else
            v:setEnabled(true)
        end
    end
    self:switchTab(idx+1)
end

function oceanExpeditionFeatsDialog:switchTab(type)
    self:refreshList()
    if self.listTv then
        self.listTv:reloadData()
    end
    if self.noNumLb then
        if self.tvNum<=0 then
            self.noNumLb:setVisible(true)
        else
            self.noNumLb:setVisible(false)
        end
    end
end

function oceanExpeditionFeatsDialog:refreshList()

    self.dataList = oceanExpeditionVoApi:getApplyInfoList(4)
    self.showData = {}

    for k,v in pairs(self.dataList) do
        local flag = false
        if self.selectedTabIndex==1 and (v.job==2 or v.job==1) then
            flag = true
        elseif self.selectedTabIndex==0 then
            flag = true 
        end
        if flag==true then
            table.insert(self.showData,v)
        end
    end
    self.tvNum = SizeOfTable(self.showData)
    local function sortAsc(a, b)
        if a.job==b.job then
            return a.fc > b.fc
        else
            return a.job < b.job
        end
    end
    table.sort(self.showData,sortAsc)
end

--设置对话框里的tableView
function oceanExpeditionFeatsDialog:initTableView()
    
    self:refreshList()

    local posXTb = {40,130,230,380,530}
    local widthTb = {80,100,100,200,100}
    local strTb = {getlocal("allianceDomain_war_mem_idx"),getlocal("local_war_office_office"),getlocal("oceanExpedition_member_team"),getlocal("RankScene_name"),getlocal("city_info_power")}
    for k,v in pairs(strTb) do
        local strLb  = GetTTFLabelWrap(v,G_t4,CCSizeMake(widthTb[k],0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        strLb:setAnchorPoint(ccp(0.5,0.5))
        strLb:setPosition(25+posXTb[k],G_VisibleSizeHeight-195)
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
function oceanExpeditionFeatsDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.tvBgWidth,self.cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellData = self.showData[idx+1]

        local backSprie = CCSprite:createWithSpriteFrameName("newRankItemBg.png")
        backSprie:setAnchorPoint(ccp(0.5,0.5))
        backSprie:setPosition(ccp(self.tvBgWidth/2,self.cellHeight/2))
        cell:addChild(backSprie,1)

        local bgWidth = backSprie:getContentSize().width
        local bgHeight = backSprie:getContentSize().height

        local posXTb = {40,130,230,380,530}
        local widthTb = {80,100,100,200,100}
        local strTb = {idx+1,getlocal("oceanExpedition_member_role_"..cellData.job),getlocal("oceanExpedition_member_team_"..cellData.tid),cellData.nickname,FormatNumber(cellData.fc)}
        for k,v in pairs(strTb) do
            local strLb  = GetTTFLabelWrap(v,G_t11,CCSizeMake(widthTb[k],0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            strLb:setAnchorPoint(ccp(0.5,0.5))
            strLb:setPosition(posXTb[k],bgHeight/2)
            backSprie:addChild(strLb,1)
        end

        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    end
end

function oceanExpeditionFeatsDialog:dispose()

    self.bgLayer:removeFromParentAndCleanup(true)
    self.bgLayer = nil

    self = nil    


end