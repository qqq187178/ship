-- 设置队员出战顺序
oceanExpeditionSetIndexDialog=commonDialog:new()

function oceanExpeditionSetIndexDialog:new(teamId)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.showData = {}
    nc.listTv = nil
    nc.tvNum = 0

    nc.cellBgTb = {}
    nc.actionFlag = false

    nc.teamId = teamId

    return nc
end

function oceanExpeditionSetIndexDialog:resetTab()
    
    self.panelLineBg:setAnchorPoint(ccp(0.5,1))
    self.panelLineBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-90)
    -- self.panelLineBg:setContentSize(CCSizeMake(self.panelLineBg:getContentSize().width,G_VisibleSizeHeight-200))

    local function saveHander()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local checkFlag,param = oceanExpeditionVoApi:checkCanSetTroops()
        if checkFlag>0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("oceanExpedition_setTroop_prompt_"..checkFlag,{param}),28)
            self:tabClickColor(self.oldSelectedTabIndex)
            do return end
        end
        local function saveCallBack()
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("BossBattle_saveOk"),28)
            self:close()
        end
        oceanExpeditionVoApi:requestSaveMemberBattleIdx(saveCallBack,self.showData)
    end
    local saveItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",saveHander,nil,getlocal("collect_border_save"),26)
    saveItem:setAnchorPoint(ccp(0.5,0.5))
    saveItem:setPosition(G_VisibleSizeWidth/2,55)
    saveItem:setScale(0.85)

    local saveMenu = CCMenu:createWithItem(saveItem)
    saveMenu:setPosition(0,0)
    saveMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(saveMenu)
end

function oceanExpeditionSetIndexDialog:refreshList()
    local teamInfo = oceanExpeditionVoApi:getMyServerTeamInfo(self.teamId)
    self.showData = G_clone(teamInfo.memberList or {})
    self.tvNum = SizeOfTable(self.showData)
end

--设置对话框里的tableView
function oceanExpeditionSetIndexDialog:initTableView()
    
    self:refreshList()

    local posXTb = {35,160,300}
    local widthTb = {50,200,80}
    local strTb = {getlocal("allianceDomain_war_mem_idx"),getlocal("RankScene_name"),getlocal("city_info_power")}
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
    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd=LuaEventHandler:createHandler(tvCallBack)
    self.listTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.tvBgWidth,G_VisibleSizeHeight-250),nil)
    self.listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.listTv:setPosition(ccp(25,110))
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
function oceanExpeditionSetIndexDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.tvBgWidth,self.cellHeight*self.tvNum)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        for k=1,self.tvNum do

            local cellData = self.showData[k]

            local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(4,4,2,2),function()end)
            backSprie:setContentSize(CCSizeMake(self.tvBgWidth,self.cellHeight))
            backSprie:setAnchorPoint(ccp(0,0))
            backSprie:setPosition(0,(self.tvNum-k)*self.cellHeight)
            backSprie:setOpacity(0)
            cell:addChild(backSprie)

            self.cellBgTb[k] = backSprie

            local bgWidth = backSprie:getContentSize().width
            local bgHeight = backSprie:getContentSize().height

            local posXTb = {35,160,300}
            local widthTb = {50,200,80}
            local strTb = {k,cellData[1],FormatNumber(cellData[3])}
            for k,v in pairs(strTb) do
                local strLb  = GetTTFLabelWrap(v,G_t11,CCSizeMake(widthTb[k],0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                strLb:setAnchorPoint(ccp(0.5,0.5))
                strLb:setPosition(posXTb[k],bgHeight/2)
                if k==1 then
                    strLb:setTag(12)
                end
                backSprie:addChild(strLb,1)
            end

            local lineSp=LuaCCScale9Sprite:createWithSpriteFrameName("new_small_line.png",CCRect(9,0,2,2),function()end)
            lineSp:setContentSize(CCSizeMake(backSprie:getContentSize().width-10,lineSp:getContentSize().height))
            lineSp:setAnchorPoint(ccp(0.5,0.5))
            lineSp:setPosition(backSprie:getContentSize().width/2,0)
            backSprie:addChild(lineSp)

            self:initBtn(backSprie,k)
        end
        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    end
end

function oceanExpeditionSetIndexDialog:initBtn(parentSp,k)

    local btnChild = parentSp:getChildByTag(11)
    local lbChild = parentSp:getChildByTag(12)
    -- print("btnChild",btnChild)
    if btnChild then
        btnChild:removeFromParentAndCleanup(true)
        btnChild = nil

        if lbChild then
            lbChild = tolua.cast(lbChild,"CCLabelTTF")
            if lbChild then
                lbChild:setString(k)
            end
        end
    end

    local operateMenu = CCMenu:create()
    local function operateHander(tag)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if self.actionFlag==true then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("oceanExpedition_operate_quickly"),28)
            do return end
        end
        self.actionFlag = true
        local btnType = math.floor(tag/100)
        local memberIdx = tag%100
        -- print("tag==",tag,btnType,memberIdx)
        self:exchangeHandler(btnType,memberIdx)
    end
    local posXTb1 = {400,475,550}
    -- self.btnTb[k] = {}
    for kk=1,3 do
        local operateItem = GetButtonItem6("oe_idx_btn_"..kk..".png",operateHander)
        operateItem:setAnchorPoint(ccp(0.5,0.5))
        operateItem:setPosition(posXTb1[kk],parentSp:getContentSize().height/2)

        operateMenu:addChild(operateItem)
        operateItem:setTag(kk*100+k)

        -- 第一行不可向上
        if k==1 and kk==1 then
            operateItem:setEnabled(false)
        end
        -- 最后一行不可向下
        if k==self.tvNum and kk==2 then
            operateItem:setEnabled(false)
        end
        -- self.btnTb[k][kk] = operateItem
    end
    operateMenu:setPosition(0,0)
    operateMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    operateMenu:setTag(11)
    parentSp:addChild(operateMenu)
end

function oceanExpeditionSetIndexDialog:exchangeHandler(operateType,memberIdx)

    if operateType==1 then
        local tmp = self.showData[memberIdx]
        self.showData[memberIdx] = self.showData[memberIdx-1]
        self.showData[memberIdx-1] = tmp

        if self.cellBgTb[memberIdx] and self.cellBgTb[memberIdx-1] then

            -- 先重新初始化按钮
            self:initBtn(self.cellBgTb[memberIdx],memberIdx-1)
            self:initBtn(self.cellBgTb[memberIdx-1],memberIdx)

            local moveAc = CCMoveTo:create(0.2,ccp(self.cellBgTb[memberIdx-1]:getPositionX(),self.cellBgTb[memberIdx-1]:getPositionY()))
            self.cellBgTb[memberIdx]:runAction(moveAc)

            local moveAc1 = CCMoveTo:create(0.2,ccp(self.cellBgTb[memberIdx]:getPositionX(),self.cellBgTb[memberIdx]:getPositionY()))
            local function resetFlag()
                self.actionFlag = false
            end
            local resetFunc=CCCallFunc:create(resetFlag)
            local seq = CCSequence:createWithTwoActions(moveAc1,resetFunc)
            self.cellBgTb[memberIdx-1]:runAction(seq)

            local tmpSp = self.cellBgTb[memberIdx]
            self.cellBgTb[memberIdx] = self.cellBgTb[memberIdx-1]
            self.cellBgTb[memberIdx-1] = tmpSp
        end
    elseif operateType==2 then
        local tmp = self.showData[memberIdx]
        self.showData[memberIdx] = self.showData[memberIdx+1]
        self.showData[memberIdx+1] = tmp

        if self.cellBgTb[memberIdx] and self.cellBgTb[memberIdx+1] then

            -- 先重新初始化按钮
            self:initBtn(self.cellBgTb[memberIdx],memberIdx+1)
            self:initBtn(self.cellBgTb[memberIdx+1],memberIdx)

            local moveAc = CCMoveTo:create(0.2,ccp(self.cellBgTb[memberIdx+1]:getPositionX(),self.cellBgTb[memberIdx+1]:getPositionY()))
            self.cellBgTb[memberIdx]:runAction(moveAc)

            local moveAc1 = CCMoveTo:create(0.2,ccp(self.cellBgTb[memberIdx]:getPositionX(),self.cellBgTb[memberIdx]:getPositionY()))
            local function resetFlag()
                self.actionFlag = false
            end
            local resetFunc=CCCallFunc:create(resetFlag)
            local seq = CCSequence:createWithTwoActions(moveAc1,resetFunc)
            self.cellBgTb[memberIdx+1]:runAction(seq)

            local tmpSp = self.cellBgTb[memberIdx]
            self.cellBgTb[memberIdx] = self.cellBgTb[memberIdx+1]
            self.cellBgTb[memberIdx+1] = tmpSp
        end
    else
        local tmp = G_clone(self.showData[memberIdx])
        table.remove(self.showData,memberIdx)
        table.insert(self.showData,1,tmp)

        if self.listTv then
            self.listTv:reloadData()
        end
        self.actionFlag = false
    end
end

function oceanExpeditionSetIndexDialog:showCompleted()
    G_hideAllCommonDialog(self)
end

function oceanExpeditionSetIndexDialog:dispose()

    self.bgLayer:removeFromParentAndCleanup(true)
    self.bgLayer = nil

    self = nil    

    G_displayAllCommonDialog()


end