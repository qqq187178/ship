-- 间谍 联盟宝箱
spyAllianceBoxSD=newSmallDialog:new()

function spyAllianceBoxSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.selectTabIdx = 1
    nc.leftTimeTb = {}
    nc.tvTB = {}

    return nc
end

function spyAllianceBoxSD:initOtherParams(params)
end

function spyAllianceBoxSD:disposeOther()
    base:removeFromNeedRefresh(self)
end

function spyAllianceBoxSD:initContent()    
    local tabNum = 2
    self.layerTb = {}
    local tabItemTb = {}
    local function onClickTab(tag)
        PlayEffect(audioCfg.mouseClick)
        if self.layerTb[tag] == nil then
            local function initLayer()
                local layer = CCLayer:create()
                layer:setContentSize(CCSizeMake(self.conW, self.conH-60))
                if self.selectTabIdx == tag then
                    layer:setPosition(0,0)
                    layer:setVisible(true)
                else
                    layer:setPosition(-9999,-9999)
                    layer:setVisible(false)
                end
                self.contentBg:addChild(layer)
                self:initTabLayer(layer,tag)
                self.layerTb[tag] = layer
            end
            if tag == 1 then
                initLayer()
            else
                spyVoApi:getUnionBox(initLayer)
            end
        end
        if self.selectTabIdx ~= tag then
            for k,v in pairs(tabItemTb) do
                local tabBtnLabel=tolua.cast(v:getChildByTag(31),"CCLabelTTF")
                if v:getTag()==tag then
                    v:setEnabled(false)
                    self.selectTabIdx = tag
                else
                    v:setEnabled(true)
                end
            end
            for k,v in pairs(self.layerTb) do
                if k == tag then
                    v:setPosition(0,0)
                    v:setVisible(true)
                else
                    v:setPosition(-9999,-9999)
                    v:setVisible(false)
                end
            end
        end
    end
    local pic1, pic2="newUI_tab_gold_1.png", "newUI_tab_gold_2.png"
    local posXTb = G_getIconSequencePosx(2,self.conW/2,self.conW/2,tabNum)
    local tabArray = CCArray:create()
    for k = 1, tabNum, 1 do

        local selectN = CCSprite:createWithSpriteFrameName(pic1)
        local selectS = CCSprite:createWithSpriteFrameName(pic2)
        local selectD = CCSprite:createWithSpriteFrameName(pic2)
        local tabItem = CCMenuItemSprite:create(selectN,selectS,selectD)
        tabItem:registerScriptTapHandler(onClickTab)
        tabItem:setAnchorPoint(ccp(0.5,1))
        tabItem:setPosition(posXTb[k],self.conH-3)
        tabItem:setTag(k)
        tabItem:setEnabled(k~=self.selectTabIdx)
        tabArray:addObject(tabItem)

        local tabStr = getlocal("spy_boxTab"..k)
        local lb = G_addWrapLb(tabItem, ccp(G_getW(tabItem)/2,G_getH(tabItem)/2), tabStr, G_getLS(22,18), G_getW(tabItem), {tag = 31, anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

        tabItemTb[k] = tabItem
    end
    local tabMenu = CCMenu:createWithArray(tabArray)
    tabMenu:setPosition(ccp(0,0))
    tabMenu:setTouchPriority(-(self.layerNum-1)*20-9)
    self.contentBg:addChild(tabMenu,1)

    onClickTab(self.selectTabIdx)

    self.addTableViewForbidSp = true -- 增加屏蔽层
    self.tvForbidCfg = { {self.conH, 0}, 5}

    base:addNeedRefresh(self)
end

function spyAllianceBoxSD:initTabLayer(parent,tabIdx)

    local layer = tolua.cast(parent:getChildByTag(101),"CCLayer")
    if layer then
        layer:removeFromParentAndCleanup(true)
        layer = nil
    end
    layer = CCLayer:create()
    layer:setContentSize(CCSizeMake(G_getW(parent), G_getH(parent)))
    layer:setPosition(0,0)
    layer:setTag(101)
    parent:addChild(layer,1)

    if tabIdx == 2 and allianceVoApi:getSelfAlliance() == nil then
        G_addWrapLb(layer, ccp(G_getW(layer)/2, G_getH(layer)/2), getlocal("ac_zlcb_wjt"), G_t4, 450, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
        do return end
    end

    local tv = nil
    local tvHeight = G_getH(layer)

    if tabIdx == 2 then
        G_addWrapLb(layer, ccp(G_getW(layer)/2, G_getH(layer)-20), getlocal("activity_zsfd_today",{spyVoApi:getRewardBoxLeftNum(),spyVoApi:getCfg("unionget")}), G_getLS(20,16), 450, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
        tvHeight = tvHeight - 40
    end

    local cellWidth = self.conW - 10
    local cellHeight = 100
    local list = tabIdx == 1 and spyVoApi:getAllianceBoxList() or spyVoApi:getCanShowShareBoxList()
    local tvNum = SizeOfTable(list)
    self.leftTimeTb[tabIdx] = {}
    local function tvCallBack(handler, fn, idx, cel)
        if fn=="numberOfCellsInTableView" then
            return tvNum
        elseif fn=="tableCellSizeForIndex" then
            return  CCSizeMake(cellWidth, cellHeight)
        elseif fn=="tableCellAtIndex" then
        
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local cellBg = G_addScale9Sp(cell, ccp(cellWidth/2,cellHeight/2), "newUI_bkg6.png", CCRect(13, 13, 2, 2), CCSizeMake(cellWidth,cellHeight-8), {anchorCcp=ccp(0.5,0.5), childNum=1})
            local bgWidth, bgHeight = G_getW(cellBg), G_getH(cellBg)

            local function displayBox()
                if tv and tv:getScrollEnable()==true and tv:getIsScrolled()==false then
                    if G_checkClickEnable()==false then
                        do return end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    spyVoApi:showAllianceBoxDisplaySD(self.layerNum+1,self)
                end
            end
            local iconSp = G_addSp(cellBg, ccp(55, bgHeight/2), "other_pIcon_spy_box.png", {layerNum=self.layerNum, touchNum=3, callFun=displayBox, anchorCcp=ccp(0.5, 0.5), childNum=1})
            
            local cellIdx = idx + 1
            local cellData = list[cellIdx]
            local cfg = spyVoApi:getCfg("box")[cellData[1]]
            if tabIdx == 1 then
                local status, leftTime = spyVoApi:getInformationStatus(cellData)

                G_addWrapLb(cellBg, ccp(125,bgHeight-25), getlocal("spy_allianceBox"), G_getLS(20,16), 200, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})

                if leftTime and leftTime > 0 then
                    local leftTimeLb = G_addWrapLb(cellBg, ccp(125,25), getlocal("ac_ryml_lb7",{GetTimeStrForFleetSlot(leftTime)}), G_getLS(20,16), 240, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})
                    if self.leftTimeTb[tabIdx] == nil then
                        self.leftTimeTb[tabIdx] = {}
                    end
                    self.leftTimeTb[tabIdx][cellData[7]] = leftTimeLb
                end

                if status == 3 then
                    local function clickHandler()
                        if tv and tv:getScrollEnable()==true and tv:getIsScrolled()==false then
                            if G_checkClickEnable()==false then
                                do return end
                            else
                                base.setWaitTime=G_getCurDeviceMillTime()
                            end
                            PlayEffect(audioCfg.mouseClick)
                            if allianceVoApi:getSelfAlliance() == nil then
                                G_showTipsDialog(getlocal("spy_box_prompt1"))
                                do return end
                            end
                            local function rCallBack()
                                G_showTipsDialog(getlocal("shareSuccess"))
                                self:refreshLayer(tabIdx)
                                self:refreshLayer(3-tabIdx)
                            end
                            spyVoApi:spyShare(rCallBack, cellData[7])
                        end
                    end
                    G_addBtn(cellBg, self.layerNum, ccp(bgWidth-10, bgHeight/2), getlocal("read_email_report_share"), "newUI_btn4.png", "newUI_btn4.png", clickHandler, {useBtn6=true, anchorCcp=ccp(1,0.5), touchNum=3})
                end
            else
                local params = {}
                params.posX = 110
                params.headWidth = 70
                params.posY = bgHeight - 11
                params.parent = cellBg
                params.pic = cellData[3][2]
                params.border = cellData[3][3] or ""
                params.add = cellData[3][4] or ""
                G_addPhotoCommon(params)

                G_addWrapLb(cellBg, ccp(195,bgHeight/2), cellData[3][1], G_getLS(20,16), 150, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})

                local function clickHandler()
                    if tv and tv:getScrollEnable()==true and tv:getIsScrolled()==false then
                        if G_checkClickEnable()==false then
                            do return end
                        else
                            base.setWaitTime=G_getCurDeviceMillTime()
                        end
                        PlayEffect(audioCfg.mouseClick)
                        if spyVoApi:getShareBoxStatus(cellData) == 1 and spyVoApi:getRewardBoxLeftNum() > 0 then
                            local function rCallBack()
                                G_showTipsDialog(getlocal("receivereward_received_success"))
                                self:refreshLayer(tabIdx)
                                if self.parent and self.parent.refreshSpyBoxNumLb then
                                    self.parent:refreshSpyBoxNumLb()
                                end
                            end
                            spyVoApi:receiveBox(rCallBack, cellData[2], cellData[5], cellData[6])
                        else
                            local function rCallBack(data)
                                spyVoApi:showAllianceBoxLogSD(self.layerNum+1,self,data)
                            end
                            spyVoApi:getUnionBoxLog(rCallBack, cellData[2], cellData[5], cellData[6])
                        end
                    end
                end
                local btnPic, btnStr = "newUI_btn5.png", getlocal("alliance_list_check_info")
                if spyVoApi:getShareBoxStatus(cellData) == 1 and spyVoApi:getRewardBoxLeftNum() > 0 then
                    btnPic = "newUI_btn6.png"
                    btnStr = getlocal("daily_scene_get")
                end
                local btnItem = G_addBtn(cellBg, self.layerNum, ccp(0,0), btnStr, btnPic, btnPic, clickHandler, {useBtn6=true, anchorCcp=ccp(1,0), touchNum=3})
                btnItem:setAnchorPoint(ccp(1,0))
                btnItem:setPosition(bgWidth-10, 8)

                if cellData[5] then
                    local leftTime = cellData[5] - base.serverTime
                    if leftTime > 0 then
                        local leftTimeLb = G_addWrapLb(btnItem, ccp(G_getW(btnItem)/2,G_getH(btnItem)+3), GetTimeStrForFleetSlot(leftTime), G_getLS(20,16), 120, {anchorCcp=ccp(0.5,0), childNum=1, lbType="center", lbTypeV="bottom"})
                        if self.leftTimeTb[tabIdx] == nil then
                            self.leftTimeTb[tabIdx] = {}
                        end
                        self.leftTimeTb[tabIdx][cellData[7]] = leftTimeLb
                    end
                end
            end

            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end
    local hd= LuaEventHandler:createHandler(tvCallBack)
    tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(cellWidth, tvHeight),nil)
    tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    tv:setPosition(5,0)
    tv:setMaxDisToBottomOrTop(50)
    layer:addChild(tv)
    self.tvTB[tabIdx] = tv

    if tvNum <= 0 then
        G_addWrapLb(layer, ccp(G_getW(layer)/2, G_getH(layer)/2), getlocal("email_zanwu"), G_t4, 450, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
    end
end

function spyAllianceBoxSD:refreshLayer(tabIdx)
    if self.layerTb[tabIdx] == nil then
        do return end
    end
    self.pauseTick = true
    G_showLoginLoading()
    self:initTabLayer(self.layerTb[tabIdx],tabIdx)
    G_cancleLoginLoading()
    self.pauseTick = nil
end

function spyAllianceBoxSD:tick()
    if G_isNull(self.dialogLayer) == true then
        do return end
    end
    if self.pauseTick == true then
        do return end
    end

    local function refreshLeftTime(tabIdx)
        if self.leftTimeTb and self.leftTimeTb[tabIdx] then
            for k,v in pairs(self.leftTimeTb[tabIdx]) do
                local boxInfo = tabIdx == 1 and spyVoApi:getBoxInfoData(k) or spyVoApi:getShareBoxData(k)
                if boxInfo == nil then -- 有宝箱失效了，需要刷新列表
                    self:refreshLayer(tabIdx)
                    do return end
                end
                if tabIdx == 1 then
                    local status, leftTime = spyVoApi:getInformationStatus(boxInfo)
                    if leftTime and leftTime > 0 then
                        if G_isNull(v) == false then
                            v:setString(getlocal("ac_ryml_lb7",{GetTimeStrForFleetSlot(leftTime)}))
                        end
                    else
                        self:refreshLayer(tabIdx)
                        do return end
                    end
                else
                    if boxInfo[5] then
                        local leftTime = boxInfo[5] - base.serverTime
                        if leftTime > 0 then
                            if G_isNull(v) == false then
                                v:setString(GetTimeStrForFleetSlot(leftTime))
                            end
                        else
                            self:refreshLayer(tabIdx)
                            do return end
                        end
                    end
                end
            end
        end
    end
    refreshLeftTime(self.selectTabIdx)
    refreshLeftTime(3-self.selectTabIdx)
    
end




