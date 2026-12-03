acSrcxDialog = commonDialog:new()

function acSrcxDialog:new(refreshCallFunc)
    local nc={}
    setmetatable(nc, self)

    nc.refreshCallFunc=refreshCallFunc

    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    G_ap("public/acSrcx/acSrcxImages")

    return nc
end

function acSrcxDialog:dispose()

    if self.refreshCallFunc then
        self.refreshCallFunc()

    end
    
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    if self.resetListener then
        eventDispatcher:removeEventListener("overADay", self.resetListener)
        self.resetListener = nil
    end
    if self.refreshListener then
        eventDispatcher:removeEventListener("acSrcx.refresh", self.refreshListener)
        self.refreshListener = nil
    end
    self = nil
    G_rp("public/acSrcx/acSrcxImages")
end

function acSrcxDialog:initTableView()

    self.panelLineBg:setVisible(false)
    -- self.panelShadeBg:setVisible(true)
    -- self.panelTopLine:setVisible(false)
    -- self.topShadeBg:setVisible(false)

    --重置刷新
    self.resetListener = function ()
        self:refresh()
    end
    if eventDispatcher:hasEventHandler("overADay", self.resetListener) == false then
        eventDispatcher:addEventListener("overADay", self.resetListener)
    end

    self.refreshListener = function ()
        self:refresh()
    end
    if eventDispatcher:hasEventHandler("acSrcx.refresh", self.refreshListener) == false then
        eventDispatcher:addEventListener("acSrcx.refresh", self.refreshListener)
    end

    local function realSwitchSubTab(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data then
            acSrcxVoApi:updateData(sData.data)
            self:initTitle()
            eventDispatcher:dispatchEvent("acSrcxSD.refresh", {})
        end
    end
    socketHelper:srcx_get(nil,nil,realSwitchSubTab)
end

function acSrcxDialog:initTitle()
    local vo = acSrcxVoApi:getAcVo()

    local banner = G_addSp(self.bgLayer, ccp(G_SW/2,G_SH - 80),"acSrcx_banner1.png",{anchorCcp=ccp(0.5,1),childNum = 3,layerNum=self.layerNum,touchNum=5})
    -- 活动时间和info按钮
    local time1 = G_addLb(self.bgLayer,ccp(G_SW/2,G_SH-90)," ",20,{anchorCcp=ccp(0.5,1), childNum=4})
    time1:setColor(G_ColorYellowPro)

    local timeStr = activityVoApi:getActivityTimeStr(vo.st,vo.et)
    local timeLabel = G_addLb(self.bgLayer,ccp(time1:getPositionX(), time1:getPositionY()-G_getH(time1)-5),"",20,{anchorCcp=ccp(0.5,1), childNum=4})

    self.acTimeLb1 = time1
    self.acTimeLb2 = timeLabel
    local timeStr1 = getlocal("activity_timeLabel")
    local timeStr2 = activityVoApi:getActivityTimeStr(vo.st,vo.et-86400)
    if acSrcxVoApi:isRewardTime() == true then
        local acDays = #vo.acCfg.itemList
        timeStr1 = getlocal("serverCompetition_status_3")
        timeStr2 = activityVoApi:getActivityTimeStr(vo.st+acDays*86400, vo.et)
    end
    self.acTimeLb1:setString(timeStr1)
    self.acTimeLb2:setString(timeStr2)

    G_addInfoBtn(banner, self.layerNum, ccp(G_getW(banner) - 30, G_getH(banner) - 30), 4, "acSrcx_info",{touchNum=13, childNum=3})

    --banner上两段文字
    local descLb1 = G_addLb(banner, ccp(20, 150), getlocal("acSrcx_bannerLb1"), G_getLS(27,18), {anchorCcp=ccp(0, 0),fColor=G_ColorYellow})
    descLb1:setRotationX(10)
    G_addLb(banner, ccp(descLb1:getPositionX(), 120), getlocal("acSrcx_bannerLb2"), G_getLS(22,16), {anchorCcp=ccp(0, 0)})

    --订单按钮
    local function showOrderSD()
        local function callBack()
            -- 刷新红点
            if G_isNull(self.noticeRedSp) == false then
                local canReward = acSrcxVoApi:canReward()
                self.noticeRedSp:setVisible(canReward)
            end
        end
        local function realSwitchSubTab(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data then
                acSrcxVoApi:updateData(sData.data)
                acSrcxVoApi:openOrderListSD(self.layerNum,callBack)
            end
        end
        socketHelper:srcx_get(nil,nil,realSwitchSubTab)
    end
    local btnOrder = G_addBtn(banner, self.layerNum, ccp(G_getW(banner)-75,90), nil, "adj_icon_order.png", "adj_icon_order.png", showOrderSD, {touchNum = 13})

    -- 奖励提示红点
    self.noticeRedSp = G_addSp(btnOrder, ccp(G_getW(btnOrder)-15, G_getH(btnOrder)-15),"newNumBg.png",{anchorCcp=ccp(0, 0),childNum = 3, noTouch=true})
    local canReward = acSrcxVoApi:canReward()
    self.noticeRedSp:setVisible(canReward)

    --天数页签
    self.tabNum = #vo.acCfg.itemList
    self.curTabIdx = math.min(acSrcxVoApi:getCurDay(), self.tabNum)
    local tabBg = G_addScale9Sp(self.bgLayer, ccp(G_SW/2,G_SH - 80 - G_getH(banner) + 35), "acSrcx_tab2Bg.png", CCRect(5, 15, 1, 1), CCSizeMake(640, 31), {anchorCcp=ccp(0.5, 1)} )
    self.subTabs = {}
    self.tabLbs = {}

    local cellWidth,cellHeight = 225,50
    local cellNum = self.tabNum
    local listTv
    local function showStoneTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(cellWidth,cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local function clickTab()
                if listTv and listTv:getScrollEnable()==true and listTv:getIsScrolled()==false then
                else
                    return
                end

                self.curTabIdx = idx + 1
                for k, v in pairs(self.subTabs) do
                    if k == self.curTabIdx then
                        self.subTabs[k]:setEnabled(false)
                        self.tabLbs[k]:setColor(G_ColorWhite)
                    else
                        self.subTabs[k]:setEnabled(true)
                        self.tabLbs[k]:setColor(ccc3(168, 168, 168))
                    end
                end
                self:refresh()
            end

            local subTabBtn=CCMenu:create()
            local subTabItem=CCMenuItemImage:create("acSrcx_tab2.png", "acSrcx_tab2D.png","acSrcx_tab2D.png")
            subTabItem:setAnchorPoint(ccp(0,0))
            subTabItem:registerScriptTapHandler(clickTab)
            local lb=GetTTFLabelWrap(getlocal("activity_sevendays_dayCount",{idx + 1}),G_getLS(20,16),CCSizeMake(subTabItem:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter,"Helvetica-bold")
            lb:setPosition(CCPointMake(subTabItem:getContentSize().width/2,subTabItem:getContentSize().height/2+5))
            subTabItem:addChild(lb)
            self.tabLbs[idx + 1] = lb
            self.subTabs[idx + 1]=subTabItem
            subTabBtn:addChild(subTabItem)
            subTabBtn:setPosition(ccp(0,0))
            subTabBtn:setTouchPriority(-(self.layerNum-1)*20-13)
            cell:addChild(subTabBtn)
            if idx + 1 == self.curTabIdx then
                subTabItem:setEnabled(false)
            end
            if idx + 1 ~= self.tabNum then
                G_addSp(cell, ccp(185,15),"acSrcx_tab2Arrow.png",{anchorCcp=ccp(0,0),childNum = 4})
            end

            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end
    local hd1= LuaEventHandler:createHandler(showStoneTvCallBack)
    listTv=LuaCCTableView:createHorizontalWithEventHandler(hd1,CCSizeMake(tabBg:getContentSize().width-10,cellHeight),nil)
    listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-15)
    listTv:setPosition(5,G_getH(tabBg)/2 - cellHeight/2)
    listTv:setMaxDisToBottomOrTop(0)
    listTv:recoverToRecordPoint(ccp(-(math.min(self.curTabIdx-1,self.tabNum-3))*cellWidth,0))
    tabBg:addChild(listTv)

    G_addScale9Sp(self.bgLayer, ccp(G_SW/2, G_SH-80), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_SW, 290), {childNum = 1,anchorCcp = ccp(0.5,1), opacity = 0, priority = -(self.layerNum-1)*20-10, callFun = function()end})

    self:refreshCfg()
    --可购买道具的列表
    local cellH = 162
    local function getLenFun()
        local result = 0
        if vo.acCfg.itemList[self.curTabIdx] then
            for k, v in pairs(vo.acCfg.itemList[self.curTabIdx]) do
                result = result + 1
            end
        end
        return result
    end
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv2(self.bgLayer, ccp(0,20), self.layerNum, CCSizeMake(G_VisibleSizeWidth, G_SH-390), callFun, callFun2, cellH, nil, {getLenFun = getLenFun,touchNum = 9,anchorPoint=ccp(0,0),childNum=9})
end

function acSrcxDialog:refresh(needRecover)
	if self then
	    if self.tv then
            self:refreshCfg()
	    	local recordPoint=self.tv:getRecordPoint()
			self.tv:reloadData()
            if needRecover == true then
                self.tv:recoverToRecordPoint(recordPoint)
            end
	    end

        -- 刷新红点
        if G_isNull(self.noticeRedSp) == false then
            local canReward = acSrcxVoApi:canReward()
            self.noticeRedSp:setVisible(canReward)
        end
	end
end

function acSrcxDialog:tvHandler(cell,idx,cellH)
    local itemData = self.itemList[idx + 1]
    if itemData then
        local vo = acSrcxVoApi:getAcVo()
        local cfg = vo.acCfg
        local bgPic = "acSrcx_orderBg"..itemData.bgColor..".png"
        local cellBg = G_addSp(cell, ccp(G_SW/2,cellH/2),bgPic,{anchorCcp=ccp(0.5,0.5),childNum = 4})

        local rItem = FormatItem(itemData.r)[1]
        G_addItem(cellBg, self.layerNum, ccp(15,G_getH(cellBg)/2-18), 100, rItem, {anchorCcp = ccp(0,0.5),isShowNum=true})

        G_addLb(cellBg, ccp(15, G_getH(cellBg) - 16), rItem.name, G_getLS(20,16), {anchorCcp=ccp(0, 0.5)})
        local tBuyNum = tonumber(vo.orderFData[itemData.key]) or 0
        G_addLb(cellBg, ccp(125, 30), getlocal("acSrcx_lb1",{tBuyNum}), G_getLS(20,16), {anchorCcp=ccp(0, 0.5),fColor=G_ColorGreen}) --已拼
        if itemData.limit then
            local pBuyNum = vo.orderLimitTb[itemData.key] or 0
            local lbLimit = G_addLb(cellBg, ccp(125, 60), getlocal("acSrcx_lb2",{itemData.limit - pBuyNum}), G_getLS(20,16), {anchorCcp=ccp(0, 0.5)}) --限购
            if pBuyNum >= itemData.limit then
                lbLimit:setColor(ccc3(249, 78, 65))
            end
        end
        local cLb1 = G_addLb(cellBg, ccp(125, 90), getlocal("vip_tequanlibao_realCost",{itemData.showPrice}), G_getLS(20,16), {anchorCcp=ccp(0, 0.5),fColor=G_ColorGreen}) --原价
        G_addSp(cLb1, ccp(G_getW(cLb1),G_getH(cLb1)/2),"IconGold.png",{anchorCcp=ccp(0,0.5),childNum = 3})

        local curDay = math.min(acSrcxVoApi:getCurDay(), self.tabNum)
        --购买按钮判断条件：当前页面符合当前活动开启天数；商品自身限购条件；拼单按钮当前时间符合配置dailyLimit字段
        local function buyFunc1() --直接购买 批量功能
            if acSrcxVoApi:isRewardTime() == true then -- 领奖期
                G_showTipsDialog(getlocal("ac_zlhk_endToReward"))
                do return end
            end

            if itemData.limit then
                local pBuyNum = vo.orderLimitTb[itemData.key] or 0
                if itemData.limit <= pBuyNum then
                    do return end
                end
            end
            local ownGem = playerVoApi:getGems()
            if ownGem < itemData.price1 then
                local function gotoChargeFun()
                    G_goToDialog("gb",self.layerNum + 2,true)
                end
                smallDialog:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), gotoChargeFun, getlocal("dialog_title_prompt"), getlocal("ac_xrqd_lab24",{itemData.price1}), nil, self.layerNum + 1)
                do return end
            end

            local function secondConfirmFunc(num)
                local cost = itemData.price1 * num

                local function sureFunc()
                    if curDay ~= self.curTabIdx then
                        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("acSrcx_tipsCannotBuy2"), 30)
                        return
                    end

                    local function refreshFunc(fn, data)
                        playerVoApi:setGems(playerVoApi:getGems() - cost)
                        if G_checkCanRrefreshAfterRequest(self) == true then
                            self:refresh(true)
                        end
                    end
                    acSrcxVoApi:buy(itemData.key, num, refreshFunc)
                end
                -- local keyName = "acSrcx"
                -- local function secondTipFunc(sbFlag)
                --     local sValue=base.serverTime .. "_" .. sbFlag
                --     G_changePopFlag(keyName,sValue)
                -- end
                -- if G_isPopBoard(keyName) then
                --     G_showSecondConfirm(self.layerNum+1,true,true,getlocal("dialog_title_prompt"),getlocal("championshipWar_second_tip_des",{cost}),true,sureFunc,secondTipFunc)
                -- else
                --     sureFunc()
                -- end

                G_checkGem(cost,getlocal("championshipWar_second_tip_des",{cost}),self.layerNum+1,sureFunc)

            end

            local maxNum = 100
            if itemData.limit then
                local pBuyNum = vo.orderLimitTb[itemData.key] or 0
                maxNum = math.min(math.floor(ownGem/itemData.price1), itemData.limit - pBuyNum)
            else
                maxNum = math.min(math.floor(ownGem/itemData.price1), maxNum)
            end
            local params = {} -- newSmall的基础参数
            params.layerNum = self.layerNum + 1
            params.titleStr = getlocal("tender_select_num_title")
            params.width = 600
            params.height = 500
            params.jpgBg = true

            params.dataTb = {} -- newSmall的特殊处理参数
            params.dataTb.selectCallBack = secondConfirmFunc
            params.dataTb.item = rItem
            params.dataTb.btn = { pic = "newUI_btn5.png", str = getlocal("buy")}
            params.dataTb.selectMax = maxNum
            params.dataTb.selectMin = params.dataTb.selectMax > 0 and 1 or params.dataTb.selectMax
            params.dataTb.selMax = true
            params.dataTb.costItem = { pic = "IconGold.png", num = itemData.price1, scale = 1}
            G_showSelectNumNewSD(params)
        end
        local gemNum = playerVoApi:getGems()

        local buyBtn1 = G_addBtn(cellBg, self.layerNum, ccp(375,35), getlocal("acSrcx_lb3"), "newUI_btn5.png", "newUI_btn5.png", buyFunc1, {anchorCcp=ccp(0.5,0.5),fsize=G_getLS(18, 16)})
        local costlb1 = G_addLb(cellBg, ccp(363,80), itemData.price1, 20, {anchorCcp=ccp(0.5, 0.5)})
        if gemNum < itemData.price1 then
            costlb1:setColor(G_ColorRed)
        end
        G_addSp(costlb1, ccp(G_getW(costlb1),G_getH(costlb1)/2),"IconGold.png",{anchorCcp=ccp(0,0.5),childNum = 3})

        local function buyFunc2() --拼单购买
            if acSrcxVoApi:isRewardTime() == true then -- 领奖期
                G_showTipsDialog(getlocal("ac_zlhk_endToReward"))
                do return end
            end

            if playerVoApi:getGems() < itemData.price2 then
                GemsNotEnoughDialog(nil, nil, itemData.price2 - playerVoApi:getGems(), self.layerNum + 2, itemData.price2)
                do return end
            end
            if itemData.limit then
                local pBuyNum = vo.orderLimitTb[itemData.key] or 0
                if itemData.limit <= pBuyNum then
                    G_showTipsDialog(getlocal("backstage30504"))
                    do return end
                end
            end
            local function sureFunc()
                local function sdCallBack(type,useID) --发起或加入拼单的回调
                    if curDay ~= self.curTabIdx then
                        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("acSrcx_tipsCannotBuy2"), 30)
                        return
                    end
                    if ((base.serverTime - G_getWeeTs(base.serverTime)) < cfg.dailyLimit[1]) or ((G_getWeeTs(base.serverTime + 86400) - base.serverTime) < cfg.dailyLimit[2]) then
                        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("acSrcx_tipsCannotBuy"), 30)
                        return
                    end
                    if type == 1 then
                        local function realSwitchSubTab(fn, data)
                            local ret, sData = base:checkServerData(data)
                            if ret == true and sData.data then
                                acSrcxVoApi:updateData(sData.data)
                                playerVoApi:setGems(playerVoApi:getGems() - itemData.price2)
                                self:refresh(true)
                                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("acSrcx_lb7"), 30)
                            end
                        end
                        socketHelper:srcx_start(itemData.key,realSwitchSubTab)
                    elseif type == 2 then
                        local function refreshCallBack()
                            playerVoApi:setGems(playerVoApi:getGems() - itemData.price2)
                            if G_checkCanRrefreshAfterRequest(self) == true then
                                self:refresh(true)
                            end
                        end
                        acSrcxVoApi:join(itemData.key,useID, refreshCallBack)
                    end
                end
                acSrcxVoApi:openPlaceOrderSD(self.curTabIdx,itemData.key,self.layerNum,sdCallBack)
            end
            
            sureFunc()
        end
        local buyBtn2 = G_addBtn(cellBg, self.layerNum, ccp(535,35), getlocal("acSrcx_lb4"), "newUI_btn4.png", "newUI_btn4.png", buyFunc2, {anchorCcp=ccp(0.5,0.5),fsize=G_getLS(18, 16)})
        local costlb2 = G_addLb(cellBg, ccp(523,80), itemData.price2, 20, {anchorCcp=ccp(0.5, 0.5)})
        if gemNum < itemData.price2 then
            costlb2:setColor(G_ColorRed)
        end
        G_addSp(costlb2, ccp(G_getW(costlb2),G_getH(costlb2)/2),"IconGold.png",{anchorCcp=ccp(0,0.5),childNum = 3})

        if curDay ~= self.curTabIdx then
            buyBtn1:setEnabled(false)
            buyBtn2:setEnabled(false)
        end

        if itemData.limit then
            local pBuyNum = vo.orderLimitTb[itemData.key] or 0
            if itemData.limit <= pBuyNum then
                buyBtn1:setEnabled(false)
                buyBtn2:setEnabled(false)
            end
        end

        if ((base.serverTime - G_getWeeTs(base.serverTime)) < cfg.dailyLimit[1]) or ((G_getWeeTs(base.serverTime + 86400) - base.serverTime) < cfg.dailyLimit[2]) then
            buyBtn2:setEnabled(false)
        end

        self.buyBtnTb1[idx+1] = buyBtn1
        self.buyBtnTb2[idx+1] = buyBtn2
    end
end

function acSrcxDialog:refreshCfg()
    self.itemList = {}
    self.buyBtnTb1 = {}
    self.buyBtnTb2 = {}
    local vo = acSrcxVoApi:getAcVo()
    local cfg = vo.acCfg
    if cfg.itemList[self.curTabIdx] then
        local temp = G_clone(cfg.itemList[self.curTabIdx])
        for k, v in pairs(temp) do
            local itemU = v
            itemU.key = k
            self.itemList[v.index] = itemU
        end
    end
end

function acSrcxDialog:tick()
    local vo = acSrcxVoApi:getAcVo()
    local cfg = vo.acCfg
    if ((base.serverTime - G_getWeeTs(base.serverTime)) < cfg.dailyLimit[1]) or ((G_getWeeTs(base.serverTime + 86400) - base.serverTime) < cfg.dailyLimit[2]) then
        if self.buyBtnTb2 then
            for k, v in pairs(self.buyBtnTb2) do
                v:setEnabled(false)
            end
        end
    end

    -- 时间展示处理
    if acSrcxVoApi:isRewardTime() == true then
        local acDays = #vo.acCfg.itemList
        local timeStr1 = getlocal("serverCompetition_status_3")
        local timeStr2 = activityVoApi:getActivityTimeStr(vo.st+acDays*86400, vo.et)

        if G_isNull(self.acTimeLb1) == false then
            self.acTimeLb1:setString(timeStr1)
        end
        if G_isNull(self.acTimeLb2) == false then
            self.acTimeLb2:setString(timeStr2)
        end
    end
end