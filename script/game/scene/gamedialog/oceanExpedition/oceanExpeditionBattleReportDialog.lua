oceanExpeditionBattleReportDialog=commonDialog:new()

function oceanExpeditionBattleReportDialog:new(initData)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.initData = initData
   
    nc.allReportData = nil
    nc.myReportData = nil

    nc.listTv = nil
    nc.tvNum = 0
    nc.showData = nil

    return nc
end

--设置或修改每个Tab页签
function oceanExpeditionBattleReportDialog:resetTab()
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

    -- self.panelLineBg:setAnchorPoint(ccp(0.5,1))
    -- self.panelLineBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-165)

end

function oceanExpeditionBattleReportDialog:tabClick(idx)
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

function oceanExpeditionBattleReportDialog:switchTab(type)
    if type==nil then
        type=1
    end
    self:refreshList()
    if self.listTv then
        self.listTv:reloadData()
    end
    if self.noNumLb then
        if self.listTvNum>0 then
            self.noNumLb:setVisible(false)
        else
            self.noNumLb:setVisible(true)
        end
    end
end

function oceanExpeditionBattleReportDialog:formatData()

    -- 获取我的战报
    self.myReportData = oceanExpeditionVoApi:getMyReportData()

    -- 整理全军战报
    self.allReportData = {}

    local formation = self.initData.formation
    local serverData = self.initData.server
    local battleData = self.initData.battleIdx
    local turnNow = self.initData.turn

    --G_dayin(self.initData)

    local ourSid = self.initData.ourSid
    local enemySid = self.initData.enemySid

    local ourData = {}
    local enemyData = {}

    -- 起始数据
    for serverId,data in pairs(serverData) do
        local vo = {}
        for k,v in pairs(data) do
            if v>0 then -- 起始人数为0的队伍，以后不会有轮次数据，所以移除
                vo[tostring(k)] = v
            end
        end
        if serverId==ourSid then
            table.insert(ourData,vo)
        else
            table.insert(enemyData,vo)
        end
    end

    local turnNum = 0
    -- 每轮数据
    for turn,sData in pairs(battleData) do
        if turn<=turnNow then
            for serverId,data in pairs(sData) do
                if serverId==ourSid then
                    table.insert(ourData,data)
                else
                    table.insert(enemyData,data)
                end
                turnNum = turnNum + 1
            end
        end
    end

    for turn=1,turnNum do
        local ourLeft = ourData[turn]
        local ourLeftNext = ourData[turn+1]
        local enemyLeft = enemyData[turn]
        local enemyLeftNext = enemyData[turn+1]
        if ourLeft and enemyLeft and ourLeftNext and enemyLeftNext then
            for pos,num in pairs(ourLeft) do
                local vo = {}
                vo.turn = turn
                vo.ourTeam = formation[ourSid][tonumber(pos)+1]
                vo.enemyTeam = formation[enemySid][tonumber(pos)+1]
                vo.ourLose = 0
                vo.enemyLose = 0
                vo.result = 0 -- 1=我方战败 2=敌方战败 3=我方劣势 4=我方优势 5=势均力敌
                if ourLeftNext[pos] and enemyLeft[pos] and enemyLeftNext[pos] then
                    vo.ourLose = num-ourLeftNext[pos]
                    if ourLeftNext[pos]<=0 then
                        vo.result = 1
                    end
                    vo.enemyLose = enemyLeft[pos]-enemyLeftNext[pos] 
                    if enemyLeftNext[pos]<=0 then
                        vo.result = 2
                    end
                    if vo.ourLose>vo.enemyLose then
                        vo.result = 3
                    elseif vo.ourLose<vo.enemyLose then
                        vo.result = 4
                    else
                        vo.result = 5
                    end
                    table.insert(self.allReportData,vo)
                end
            end
        end
    end

    local myReport = {}
    for k,v in pairs(self.myReportData) do
        if v[2]<=turnNow then
            table.insert(myReport,v)
        end
    end
    self.myReportData = G_clone(myReport)
end

function oceanExpeditionBattleReportDialog:refreshList()

    self.showData = {}
    if self.selectedTabIndex==0 then
        self.showData = self.allReportData
    elseif self.selectedTabIndex==1 then
        for k,v in pairs(self.allReportData) do
            if v.ourTeam==oceanExpeditionVoApi:getMyTeamId() then
                table.insert(self.showData,v)
            end
        end
    else
        self.showData = self.myReportData
    end
    self.listTvNum = SizeOfTable(self.showData)
end

--设置对话框里的tableView
function oceanExpeditionBattleReportDialog:initTableView()

    self:formatData()

    self:refreshList()

    self.listTvBgWidth = G_VisibleSizeWidth-50
    self.cellHeight = 150
    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd=LuaEventHandler:createHandler(tvCallBack)
    self.listTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.listTvBgWidth,G_VisibleSizeHeight-200),nil)
    self.listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.listTv:setPosition(ccp(25,30))
    self.bgLayer:addChild(self.listTv)
    self.listTv:setMaxDisToBottomOrTop(80)

    self.noNumLb = GetTTFLabelWrap(getlocal("serverWarLocal_noData"),25,CCSizeMake(G_VisibleSizeWidth-80,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.noNumLb:setAnchorPoint(ccp(0.5,0.5))
    self.noNumLb:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
    self.bgLayer:addChild(self.noNumLb,1)
    if self.listTvNum>0 then
        self.noNumLb:setVisible(false)
    end
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function oceanExpeditionBattleReportDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.listTvNum
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.listTvBgWidth,self.cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellData = self.showData[idx+1]

        local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_item_bg.png",CCRect(25, 25, 5, 5),function()end)
        backSprie:setContentSize(CCSizeMake(self.listTvBgWidth,self.cellHeight-4))
        backSprie:setAnchorPoint(ccp(0.5,0.5))
        backSprie:setTouchPriority(-(self.layerNum-1)*20-1)
        backSprie:setPosition(self.listTvBgWidth/2,self.cellHeight/2)
        cell:addChild(backSprie,1)

        local bgWidth = backSprie:getContentSize().width
        local bgHeight = backSprie:getContentSize().height
        -- 我的战报UI不同
        if self.selectedTabIndex==2 then
            local headerPic = "cell_header_purple.png"
            local headerStr = getlocal("fight_content_result_defeat")
            local markPic = "LoseHeader.png"
            if cellData[4]==1 then
                headerPic = "cell_header_orange.png"
                headerStr = getlocal("fight_content_result_win")
                markPic = "SuccessHeader.png"
            end
            local headerBg = CCSprite:createWithSpriteFrameName(headerPic)
            headerBg:setAnchorPoint(ccp(0,1))
            headerBg:setPosition(0,bgHeight)
            backSprie:addChild(headerBg)

            local headerLb = GetTTFLabelWrap(getlocal("dimensionalWar_round",{cellData[2]})..":"..headerStr,G_t5,CCSizeMake(headerBg:getContentSize().width-50,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            headerLb:setAnchorPoint(ccp(0,0.5))
            headerLb:setPosition(20,headerBg:getContentSize().height/2)
            headerBg:addChild(headerLb)

            local markSp = CCSprite:createWithSpriteFrameName(markPic)
            markSp:setAnchorPoint(ccp(0,0.5))
            markSp:setPosition(25,bgHeight/2)
            markSp:setScale(0.3)
            backSprie:addChild(markSp)

            local enmeyNameLb = GetTTFLabelWrap(getlocal("oceanExpedition_report_vs",{cellData[3]}),G_t5,CCSizeMake(200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            enmeyNameLb:setAnchorPoint(ccp(0,0.5))
            enmeyNameLb:setPosition(markSp:getPositionX()+markSp:getContentSize().width*0.3+20,markSp:getPositionY())
            backSprie:addChild(enmeyNameLb)

            local function detailHandler()
                if self and self.listTv and self.listTv:getScrollEnable()==true and self.listTv:getIsScrolled()==false then
                    if G_checkClickEnable()==false then
                        do
                            return
                        end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    if cellData and cellData[1] then
                        local function requestCallBack(battleData)
                            if battleData then
                                battleScene:initData(battleData,self.layerNum+1)
                            end
                        end
                        oceanExpeditionVoApi:requestPersonBattleData(requestCallBack,cellData[1])
                    else
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("oceanExpedition_battle_prompt_3"),28)
                        do return end
                    end
                end
            end
            local detailItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",detailHandler,nil,getlocal("alliance_list_check_info"),27)
            detailItem:setAnchorPoint(ccp(1,0.5))
            detailItem:setScale(0.85)
            detailItem:setPosition(bgWidth-15,bgHeight/2)

            local cellMenu=CCMenu:createWithItem(detailItem)
            cellMenu:setPosition(0,0)
            cellMenu:setTouchPriority(-(self.layerNum-1)*20-2)
            backSprie:addChild(cellMenu)
        else
            local headerPic = "cell_header_green.png"
            if cellData.result==1 or cellData.result==3 then
                headerPic = "cell_header_purple.png"
            elseif cellData.result==2 or cellData.result==4 then
                headerPic = "cell_header_orange.png"
            end
            local headerBg = CCSprite:createWithSpriteFrameName(headerPic)
            headerBg:setAnchorPoint(ccp(0,1))
            headerBg:setPosition(0,bgHeight)
            backSprie:addChild(headerBg)

            local headerLb = GetTTFLabelWrap(getlocal("oceanExpedition_report_result"..cellData.result),G_t5,CCSizeMake(headerBg:getContentSize().width-50,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            headerLb:setAnchorPoint(ccp(0,0.5))
            headerLb:setPosition(20,headerBg:getContentSize().height/2)
            headerBg:addChild(headerLb)

            local ourTeamStr = getlocal("oceanExpedition_member_team_"..cellData.ourTeam)
            local enemyTeamStr = getlocal("oceanExpedition_member_team_"..cellData.enemyTeam)
            local contentLb = GetTTFLabelWrap(getlocal("oceanExpedition_report_content",{ourTeamStr,cellData.turn,enemyTeamStr,cellData.enemyLose,cellData.ourLose}),20,CCSizeMake(bgWidth-180,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            contentLb:setAnchorPoint(ccp(0,0.5))
            contentLb:setPosition(20,(bgHeight-headerBg:getContentSize().height)/2)
            backSprie:addChild(contentLb)

            local function detailHandler()
                if self and self.listTv and self.listTv:getScrollEnable()==true and self.listTv:getIsScrolled()==false then
                    if G_checkClickEnable()==false then
                        do
                            return
                        end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    local myResult = nil
                    local enemyResult = nil
                    if cellData.result==2 then
                        myResult = 1
                        enemyResult = 2
                    elseif cellData.result==1 then
                        myResult = 2
                        enemyResult = 1
                    end
                    local teamData = { {cellData.ourTeam,myResult,nil,nil },{cellData.enemyTeam,enemyResult,nil,nil} }
                    oceanExpeditionVoApi:showTeamResultDialog(self.layerNum+1,self.initData.round,self.initData.ourSid,self.initData.enemySid,teamData,true,cellData.turn)
                end
            end
            local detailItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",detailHandler,nil,getlocal("alliance_list_check_info"),27)
            detailItem:setAnchorPoint(ccp(1,0.5))
            detailItem:setScale(0.85)
            detailItem:setPosition(bgWidth-15,bgHeight/2)

            local cellMenu=CCMenu:createWithItem(detailItem)
            cellMenu:setPosition(0,0)
            cellMenu:setTouchPriority(-(self.layerNum-1)*20-2)
            backSprie:addChild(cellMenu)
        end

        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    end
end

--用户处理特殊需求,没有可以不写此方法
function oceanExpeditionBattleReportDialog:doUserHandler()

end

-- function oceanExpeditionBattleReportDialog:showCompleted()
--     G_hideAllCommonDialog(self)
-- end

function oceanExpeditionBattleReportDialog:dispose()

    self.bgLayer:removeFromParentAndCleanup(true)
    self.bgLayer = nil

    self = nil    

    -- G_displayAllCommonDialog()
end