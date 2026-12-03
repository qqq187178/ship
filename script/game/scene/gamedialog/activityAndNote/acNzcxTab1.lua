-- 活动 年中促销 第1页 促销礼包
acNzcxTab1 ={}
function acNzcxTab1:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.stepTabIdx = nil
    nc.tabItemTb = {}
    nc.tabLayerTb = {}
    nc.layerTvTb = {}
    nc.tvNumTb = {}

    G_ap("public/acZzjx2V2/acZzjx2V2")
    return nc
end

function acNzcxTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self:initContent()
    return self.bgLayer
end

function acNzcxTab1:initContent()

    self.propSumLb = GetTTFLabel(getlocal("ac_nzcx_scoreSum",{acNzcxVoApi:getSumScore()}),G_getLS(20,16))
    self.propSumLb:setAnchorPoint(ccp(1,0.5))
    self.propSumLb:setPosition(G_VisibleSizeWidth-20,G_VisibleSizeHeight-323)
    self.bgLayer:addChild(self.propSumLb)

    self:initTab() -- 阶段页签
    
end

function acNzcxTab1:initTab()
    self.tabTvWidth = G_VisibleSizeWidth
    self.tabTvHeight = 50
    self.tabPosY = G_VisibleSizeHeight-400
    self.bagData = acNzcxVoApi:getAcCfg("bagList")
    self.tabNum = SizeOfTable(self.bagData)
    self.tabCellWidth = 150
    
    local function tvCallBack(...)
        return self:eventHandlerTab(...)
    end
    local hd = LuaEventHandler:createHandler(tvCallBack)
    self.tabTv = LuaCCTableView:createHorizontalWithEventHandler(hd,CCSizeMake(self.tabTvWidth,self.tabTvHeight),nil)
    self.tabTv:setTableViewTouchPriority(-(self.layerNum-1)*20-7)
    self.tabTv:setAnchorPoint(ccp(0,0))
    self.tabTv:setPosition((G_VisibleSizeWidth-self.tabTvWidth)/2,self.tabPosY)
    self.tabTv:setMaxDisToBottomOrTop(50)
    self.bgLayer:addChild(self.tabTv)

    self:stepTabClick(1)
end

function acNzcxTab1:eventHandlerTab(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tabNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.tabCellWidth,self.tabTvHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local tabIdx = idx + 1

        local function tabHandler()
            self:stepTabClick(tabIdx)
        end

        local function clickTab()
            if self and self.tabTv and self.tabTv:getScrollEnable() == true and self.tabTv:getIsScrolled() == false then
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                tabHandler()
            end
        end
        local tabStatus, tabStr = acNzcxVoApi:getBagTabStatus(tabIdx)
        local pic1,pic2 = "newUI_tab_blue_1.png","newUI_tab_blue_2.png"
        if tabStatus == 0 then
            pic1,pic2 = "newUI_tab_gray_1.png","newUI_tab_gray_2.png"
        end
        local tabItem, tabStrLb = GetButtonItem(pic1,pic1,pic2,clickTab,nil,tabStr,G_getLS(18,16),101,nil,nil,nil,true,120)
        tabItem:setPosition(self.tabCellWidth/2,self.tabTvHeight/2)

        if tabStatus == 0 then
            tabStrLb:setPositionX(65)
            G_addSp(tabItem, ccp(tabItem:getContentSize().width-8, tabItem:getContentSize().height/2), "newUI_lock2.png", {anchorCcp=ccp(1, 0.5),childNum=2})
        end

        local redPointSp = G_addSp(tabItem, ccp(tabItem:getContentSize().width, tabItem:getContentSize().height), "newNumBg.png", {tag=37,anchorCcp=ccp(1, 1),childNum=2})
        redPointSp:setVisible(false)

        local menu = CCMenu:createWithItem(tabItem)
        menu:setPosition(0,0)
        menu:setTouchPriority(-(self.layerNum-1)*20-5)
        cell:addChild(menu)
        tabItem:setTag(tabIdx)
        tabItem.redPointSp = redPointSp
        self.tabItemTb[tabIdx] = tabItem

        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    end
end

function acNzcxTab1:stepTabClick(tabIdx)
    if self.stepTabIdx == tabIdx then
        do return end
    end
    
    for k,v in pairs(self.tabItemTb) do
        if v:getTag()==tabIdx then
            v:setEnabled(false)
            self.stepTabIdx = tabIdx
            local lb=tolua.cast(v:getChildByTag(101),"CCLabelTTF")
            lb:setColor(G_tabTitleColorSelected)
        else
            v:setEnabled(true)
            local lb=tolua.cast(v:getChildByTag(101),"CCLabelTTF")
            lb:setColor(G_tabTitleColorUnselected)
        end
    end

    self:switchLayer()
end

function acNzcxTab1:switchLayer()
    
    if self.tabLayerTb[self.stepTabIdx] == nil then
        
        local layer = CCLayer:create()
        layer:setPosition(-99999,-99999)
        layer:setVisible(false)
        self.bgLayer:addChild(layer)
        self.tabLayerTb[self.stepTabIdx] = layer

        self.layerTvWidth = G_VisibleSizeWidth
        self.layerTvHeight = self.tabPosY
        self.tvNumTb[self.stepTabIdx] = SizeOfTable(self.bagData[self.stepTabIdx])
        self.cellHeight = 240
        
        local function tvCallBack(...)
            return self:eventHandlerLayer(...)
        end
        local hd = LuaEventHandler:createHandler(tvCallBack)
        local tv = LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.layerTvWidth,self.layerTvHeight),nil)
        tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
        tv:setAnchorPoint(ccp(0,0))
        tv:setPosition((G_VisibleSizeWidth-self.layerTvWidth)/2,0)
        tv:setMaxDisToBottomOrTop(50)
        layer:addChild(tv)
        self.layerTvTb[self.stepTabIdx] = tv
    end

    for k,v in pairs(self.tabLayerTb) do
        if k == self.stepTabIdx then
            v:setPosition(0,0)
            v:setVisible(true)
        else
            v:setPosition(-99999,-99999)
            v:setVisible(false)
        end
    end
end

function acNzcxTab1:eventHandlerLayer(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNumTb[self.stepTabIdx]
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.layerTvWidth,self.cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellIdx = idx + 1
        local cellData = self.bagData[self.stepTabIdx][cellIdx]
        if cellData then

            local cellBg = LuaCCSprite:createWithSpriteFrameName("acNzcx_cell"..cellData.bgColor..".png",function()end)
            cellBg:setPosition(self.layerTvWidth/2,self.cellHeight/2)
            cell:addChild(cellBg)

            local bgWidth = cellBg:getContentSize().width
            local bgHeight = cellBg:getContentSize().height

            local vipNum,moneyNum,mType
            if G_isGermony() == true and cellData.priceDE and cellData.priceDE > 0 then
                moneyNum,mType = G_getMoneyName(cellData.priceDE)
                vipNum = cellData.vipDE
            elseif cellData.priceCN and cellData.priceCN > 0 then
                moneyNum,mType = G_getMoneyName(cellData.priceCN)
                vipNum = cellData.vipCN
            end

            if vipNum and vipNum > 0 then
                local vipPointSp = G_addSp(cellBg, ccp(20, bgHeight-5), "vipPoint.png", {anchorCcp=ccp(0, 1),childNum=2,scale=0.35})
                G_addLb(cellBg, ccp(vipPointSp:getPositionX()+vipPointSp:getContentSize().width*vipPointSp:getScale()+5, vipPointSp:getPositionY()-vipPointSp:getContentSize().height*vipPointSp:getScale()/2), vipNum, 20, {anchorCcp=ccp(0, 0.5)})
            end

            -- 返利比和价值
            local worthBgSp = G_addSp(cellBg, ccp(50, bgHeight-80), "acNzcx_redCell.png", {anchorCcp=ccp(0.5, 0.5),childNum=2})
            local worthLb = G_addWrapLb(worthBgSp, ccp(worthBgSp:getContentSize().width/2, worthBgSp:getContentSize().height/2), getlocal("ac_nzcx_worthFont"..cellData.showType,{cellData.showRate}), 20, bgHeight-75, {lbType="center",lbTypeV="center",anchorCcp=ccp(0.5, 0.5)})
            G_addSp(cellBg, ccp(173, bgHeight-100), "ac_nzcx_add_box"..cellData.icon..".png", {anchorCcp=ccp(0.5, 0.5),childNum=2})

            local menu = CCMenu:create()
            menu:setPosition(0,0)
            menu:setTouchPriority(-(self.layerNum-1)*20-3)
            cellBg:addChild(menu)

            local function checkTvScroll()
                if self.layerTvTb[self.stepTabIdx] and self.layerTvTb[self.stepTabIdx]:getScrollEnable() == true and self.layerTvTb[self.stepTabIdx]:getIsScrolled() == false then
                    return true
                else
                    return false
                end
            end

            -- 固定奖励
            local rwdTb = FormatItem(cellData.r,nil,true)
            -- 可选奖励
            local choiceR = acNzcxVoApi:getBagChoiceR(self.stepTabIdx, cellIdx) or {}
            local rwdNum = #rwdTb + #choiceR
            local rwdPosY = bgHeight - 90
            local rwdPosXTb = G_getIconSequencePosx(1,305/rwdNum,307,rwdNum)
            local iconHei = 70
            for k, v in pairs(rwdTb) do
                G_addItem(cellBg, self.layerNum, ccp(rwdPosXTb[k], rwdPosY), iconHei, v, {isShowNum=true,callFun=checkTvScroll,anchorCcp=ccp(0,0.5),touchNum=3,showFdj=true})
            end

            local function showSelectReward(tag)
                local tmpR = acNzcxVoApi:getChoiceDetail(acNzcxVoApi:getBagChoiceR(self.stepTabIdx, cellIdx, tag))
                local function choiceCallBack(propIndex)
                    if acNzcxVoApi:getBagTabStatus(self.stepTabIdx) == 0 then
                        do return end
                    end
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_hhjj_lb4"),28)
                    acNzcxVoApi:setBagChoiceId(self.stepTabIdx, cellIdx, tag, propIndex)
                    self:refreshTv()
                end
                G_showBagRewardChoiceSD({choiceIdx=acNzcxVoApi:getBagChoiceId(self.stepTabIdx, cellIdx, tag),choiceR=tmpR,choiceCallBack=choiceCallBack,layerNum=self.layerNum+1})
            end

            local function clickChoiceReward(tag)
                if checkTvScroll() == false then
                    do return end
                end
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                showSelectReward(tag)
            end

            local canTouch = true
            local btnPic = "newUI_btn3.png"
            local btnStr = cellData.bagType == 1 and getlocal("daily_lotto_tip_2") or getlocal("daily_scene_get")
            local btnStatus = acNzcxVoApi:getBagBtnStatus(self.stepTabIdx, cellIdx)
            if btnStatus == 1 and moneyNum and mType then
                btnPic = "newUI_btn2.png"
                btnStr = getlocal("ac_dybjj_lb1",{moneyNum,mType})
            elseif btnStatus == 3 then
                canTouch = false
                btnStr = getlocal("activity_hadReward")
            end

            local function clickChoiceReward2(p1,p2,tag)
                -- if checkTvScroll() == false then
                --     do return end
                -- end
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                showSelectReward(tag)
            end

            for k, v in pairs(choiceR) do
                local propIndex = acNzcxVoApi:getBagChoiceId(self.stepTabIdx, cellIdx, k)
                if propIndex == nil then
                    local choiceItem = GetButtonItem6("iconBg_blue.png",clickChoiceReward)
                    choiceItem:setAnchorPoint(ccp(0,0.5))
                    choiceItem:setPosition(rwdPosXTb[#rwdTb+k], rwdPosY)
                    menu:addChild(choiceItem)
                    choiceItem:setTag(k)
                    choiceItem:setScale(iconHei/choiceItem:getContentSize().height)
                    G_addSp(choiceItem, ccp(choiceItem:getContentSize().width/2, choiceItem:getContentSize().height/2), "ac_nzcx_add.png", {anchorCcp=ccp(0.5, 0.5),childNum=2})
                else
                    if acNzcxVoApi:getBagChoiceId(self.stepTabIdx, cellIdx, k) then
                        local propData = acNzcxVoApi:getChoiceDetail(acNzcxVoApi:getBagChoiceR(self.stepTabIdx, cellIdx, k))[acNzcxVoApi:getBagChoiceId(self.stepTabIdx, cellIdx, k)]
                        if propData then
                            G_addItem(cellBg, self.layerNum, ccp(rwdPosXTb[#rwdTb+k], rwdPosY), iconHei, propData, {callFun=checkTvScroll,touchNum=3,isShowNum=true,anchorCcp=ccp(0,0.5),showFdj=true})
                            if btnStatus ==1 or btnStatus == 2 then
                                G_addSp(cellBg, ccp(rwdPosXTb[#rwdTb+k]+iconHei, rwdPosY+iconHei/2), "newUI_replaceFlag.png", {anchorCcp=ccp(1, 1)})
                                local touchSp = G_addSp(cellBg, ccp(rwdPosXTb[#rwdTb+k], rwdPosY), "blueBg.png", {scale=iconHei/100,layerNum=self.layerNum,touchNum=5,callFun=clickChoiceReward2, anchorCcp=ccp(0, 0.5)})
                                touchSp:setOpacity(0)
                                touchSp:setTag(k)
                            end
                        end
                    end
                end
            end

            

            local function operateHandler()
                if checkTvScroll() == false then
                    do return end
                end
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                if btnStatus == 3 then
                    do return end
                end
                local tabStatus, lockTipStr, needScore = acNzcxVoApi:getBagTabStatus(self.stepTabIdx)
                if tabStatus == 0 and btnStatus == 2 then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_nzcx_tabPrompt",{needScore}),28)
                    do return end
                end

                if tabStatus == 0 then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),lockTipStr,28)
                    do return end
                end

                if btnStatus == 2 then -- 领取
                    local function rewardCallBack()
                        self:refreshTv()
                    end
                    acNzcxVoApi:requestReward(rewardCallBack, self.stepTabIdx, cellIdx)
                else
                    local price = cellData.priceCN
                    if G_isGermony() == true then
                        price = cellData.priceDE
                    end
                    local parStr = (zgmatchCfg.nzcx+price-1).."_"..self.stepTabIdx.."."..cellData.bagID
                    if G_curPlatName()=="0" then
                        ------- 直购测试接口 --------
                        local function callBack()
                            G_closeAllCommonDialog()
                        end
                        acNzcxVoApi:requestTestCharge(parStr,callBack)
                        ----- 直购测试接口 --------
                    else
                        G_gotoPay(price,parStr,self.layerNum)
                        G_closeAllCommonDialog()
                    end
                end
            end
            local btnItem = GetButtonItem6(btnPic,operateHandler,btnStr,G_getLS(20,16))
            btnItem:setPosition(bgWidth-150,35)
            btnItem:setEnabled(canTouch)
            menu:addChild(btnItem)
            btnItem:setTag(100)
        end

        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    end
end

function acNzcxTab1:tick()
    if self and self.bgLayer and tolua.cast(self.bgLayer,"CCLayer") and self.tabItemTb then
        for step, v in pairs(self.tabItemTb) do
            if v.redPointSp then
                if acNzcxVoApi:checkStepCanReward(step) == true then
                    v.redPointSp:setVisible(true)
                else
                    v.redPointSp:setVisible(false)
                end
            end
        end
    end
end

function acNzcxTab1:refreshTv(resetPos)
    if self and self.bgLayer and self.layerTvTb[self.stepTabIdx] and tolua.cast(self.bgLayer,"CCLayer") then

        if self.forbidSp == nil then
            self.forbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png",CCRect(9,9,2,2),function()end)
            self.forbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
            self.forbidSp:setAnchorPoint(ccp(0,0))
            self.forbidSp:setPosition(-9999,-9999)
            self.forbidSp:setVisible(false)
            self.forbidSp:setTouchPriority(-(self.layerNum-1)*20-10)
            self.bgLayer:addChild(self.forbidSp,20)
        end

        self.forbidSp:setPosition(0, 0)

        local recordPoint = self.layerTvTb[self.stepTabIdx]:getRecordPoint()
        self.layerTvTb[self.stepTabIdx]:reloadData()
        if resetPos ~= true then
            self.layerTvTb[self.stepTabIdx]:recoverToRecordPoint(recordPoint)
        end

        self.forbidSp:setPosition(-9999,-9999)
    end
end

function acNzcxTab1:updateUI()

end

function acNzcxTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    G_rp("public/acZzjx2V2/acZzjx2V2")
end
