acSrcxOrderListSD=newSmallDialog:new()

function acSrcxOrderListSD:new()
    local nc={
        
    }
    setmetatable(nc,self)
    self.__index=self
    return nc
end

-- 初始化内容，继承之后重写这个方法就行
function acSrcxOrderListSD:initContent()
    self.resetListener = function ()
        self:refresh()
    end
    if eventDispatcher:hasEventHandler("acSrcx.refresh", self.resetListener) == false then
        eventDispatcher:addEventListener("acSrcx.refresh", self.resetListener)
    end
    local bgWidth = self.bgLayer:getContentSize().width
    local bgHeight = self.bgLayer:getContentSize().height
    G_addScale9Sp(self.bgLayer, ccp(bgWidth/2, bgHeight), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(bgWidth, 195), {childNum = 10,anchorCcp = ccp(0.5,1), opacity = 0, priority = -(self.layerNum-1)*20-9, callFun = function()end})

    if self.closeBtn and G_isNull(self.closeBtn) == false then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-10)
    end

    self.curTabIdx = 1
    self.subTabs = {}
    local btnW = 175
    for i = 1, 3, 1 do
        local function clickTab()
            self.curTabIdx = i
            for k, v in pairs(self.subTabs) do
                if k == self.curTabIdx then
                    self.subTabs[k]:setEnabled(false)
                else
                    self.subTabs[k]:setEnabled(true)
                end
            end
            self:refresh()
        end
    
        local subTabBtn=CCMenu:create()
        local subTabItem=CCMenuItemImage:create("newUI_tab_gold_1.png", "newUI_tab_gold_2.png","newUI_tab_gold_2.png")
        subTabItem:setAnchorPoint(ccp(0,0))
        subTabItem:registerScriptTapHandler(clickTab)
        subTabItem:setScaleX(btnW/G_getW(subTabItem))

        self.subTabs[i]=subTabItem
        subTabBtn:addChild(subTabItem)
        subTabBtn:setPosition(ccp(5+(i-1)*(176),bgHeight-100))
        subTabBtn:setTouchPriority(-(self.layerNum-1)*20-13)
        self.bgLayer:addChild(subTabBtn, 1)

        local lb=GetTTFLabelWrap(getlocal("acSrcx_tabLb"..i),G_getLS(20,16),CCSizeMake(subTabItem:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter,"Helvetica-bold")
        lb:setPosition(CCPointMake(subTabBtn:getPositionX()+btnW/2, subTabBtn:getPositionY()+G_getH(subTabItem)/2))
        self.bgLayer:addChild(lb, 2)

        if i == self.curTabIdx then
            subTabItem:setEnabled(false)
        end
    end

    -- 奖励提示红点
    self.noticeRedSp = G_addSp(self.bgLayer, ccp(355, self.dialogHeight-55),"newNumBg.png",{anchorCcp=ccp(1, 0.5),childNum = 3, noTouch=true})
    local canReward = acSrcxVoApi:canReward()
    self.noticeRedSp:setVisible(canReward)

    self:getOrderList()
    local cellH = 150
    local function getLenFun()
        return #self.orderList
    end
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv2(self.bgLayer, ccp(0,25), self.layerNum, CCSizeMake(bgWidth, bgHeight-130), callFun, callFun2, cellH, nil, {getLenFun = getLenFun,touchNum = 9,anchorPoint=ccp(0,0),childNum=9})
end

function acSrcxOrderListSD:tvHandler(cell,idx,cellH)
    local vo = acSrcxVoApi:getAcVo()
    local cfg = vo.acCfg
    local cellW = self.bgLayer:getContentSize().width
    if self.orderList[idx + 1] then
        local bgWidth = self.bgLayer:getContentSize().width - 15
        local cellData = self.orderList[idx + 1]
        local cellBg = G_addScale9Sp(cell, ccp(cellW/2, cellH/2), "newUI_bkg9.png", CCRect(14, 14, 1, 1), CCSizeMake(bgWidth, 145), {childNum = 1,anchorCcp = ccp(0.5,0.5)})
        local titleBg = G_addScale9Sp(cellBg, ccp(0, G_getH(cellBg)), "newUI_bkg9.png", CCRect(14, 14, 1, 1), CCSizeMake(bgWidth, 30), {childNum = 1,anchorCcp = ccp(0, 1)})
        local timeLb = G_addLb(titleBg, ccp(10, G_getH(titleBg)/2), G_getDataTimeStr(cellData[3]), G_getLS(20,16), {anchorCcp=ccp(0, 0.5)})
        
        local itemCfg = cfg.itemList[tonumber(string.sub(cellData[2],2,2))][cellData[2]]
        local rItem = FormatItem(itemCfg.r)[1]
        G_addItem(cellBg, self.layerNum, ccp(10,60), 80, rItem, {anchorCcp = ccp(0,0.5),isShowNum=true,touchNum=3,showFdj=true})
        G_addLb(cellBg, ccp(95,80), rItem.name, G_getLS(20,16), {anchorCcp=ccp(0, 0.5),fColor=G_ColorGreen})
        local costlb2 = G_addLb(cellBg, ccp(95,40), itemCfg.price2, G_getLS(20,16), {anchorCcp=ccp(0, 0.5)})
        G_addSp(costlb2, ccp(G_getW(costlb2),G_getH(costlb2)/2),"IconGold.png",{anchorCcp=ccp(0,0.5),childNum = 3})

        if self.curTabIdx == 1 then --等待拼单中的订单
            local function showDetail()
                --如果已过期 刷新面板
                if base.serverTime > cellData[3] then
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("acSrcx_lb14"), 30)
                    self:refresh()
                    return
                end
                local useTb = vo.orderListTb[cellData.tIdx]
                local pic2 = playerVoApi:getPicOther()
                local picTb = {playerVoApi:getPic(), pic2[1] or "", pic2[2] or ""}
                acSrcxVoApi:openOrderDetailSD(true,useTb,playerVoApi:getPlayerName(),picTb,self.layerNum+1)
            end
            G_addBtn(cellBg, self.layerNum, ccp(440,35), getlocal("email_showDetail"), "newUI_btn5.png", "newUI_btn5.png", showDetail, {anchorCcp=ccp(0.5,0.5),scale=0.9,fsize=G_getLS(20,18)/0.9})
        elseif self.curTabIdx == 2 then --可领取道具的订单
            local function drawReward()
                local function realSwitchSubTab(fn, data)
                    local ret, sData = base:checkServerData(data)
                    if ret == true and sData.data then
                        acSrcxVoApi:updateData(sData.data)
                        self:refresh()
                        if sData.data.reward then
                            FormatItem2(sData.data.reward, true, true)
                        end

                        -- 打点 领拼单奖励
                        G_dadian2("ac_srcxReward_"..cellData[2], 1)

                        if G_isNull(self.noticeRedSp) == false then
                            local canReward = acSrcxVoApi:canReward()
                            self.noticeRedSp:setVisible(canReward)
                        end
                    end
                end
                socketHelper:srcx_drawReward(cellData.tIdx,realSwitchSubTab)
            end
            G_addBtn(cellBg, self.layerNum, ccp(440,35), getlocal("daily_scene_get"), "newUI_btn6.png", "newUI_btn6.png", drawReward, {anchorCcp=ccp(0.5,0.5),scale=0.9,fsize=G_getLS(20,18)/0.9})

            local playerName = cellData[6] or "Player"
            G_addLb(timeLb, ccp(G_getW(timeLb)+5,G_getH(timeLb)/2), getlocal("acSrcx_lb13",{playerName}), G_getLS(20,16), {anchorCcp=ccp(0, 0.5)})
        elseif self.curTabIdx == 3 then --失效订单
            local lbStr = getlocal("serverSeaWarTeam_buffEnd")
            local lbColor = G_ColorRed
            if cellData[5] ~= 0 then
                lbStr = getlocal("activity_hadReward")
                lbColor = G_ColorGreen
                local playerName = cellData[6] or "Player"
                G_addLb(timeLb, ccp(G_getW(timeLb)+5,G_getH(timeLb)/2), getlocal("acSrcx_lb13",{playerName}), G_getLS(20,16), {anchorCcp=ccp(0, 0.5)})
            end
            G_addLb(cellBg, ccp(440,60), lbStr, G_getLS(20,16), {anchorCcp=ccp(0.5, 0.5),fColor=lbColor})
        end
    end
end

function acSrcxOrderListSD:getOrderList() 
    local vo = acSrcxVoApi:getAcVo()
    local cfg = vo.acCfg
    self.orderList = {}
    local tempTb = G_clone(vo.orderListTb)
    for k, v in pairs(tempTb) do
        local temp = v[5]
        local temp1 = v
        temp1.tIdx = k
        --标记订单状态的值，有nil，0，1，2四种状态
        --0为过期未完成拼单，2为拼单完成奖励也领取完成
        --nil是在有效期内还未完成拼单，1是完成拼单尚未领取奖励
        if v[5] == nil then
            temp = 0
        end
        if v[5] == 0 then
            temp = 2
        end
        if temp == (self.curTabIdx - 1) then
            table.insert(self.orderList,temp1)
        end
    end
end

function acSrcxOrderListSD:refresh() 
    self:getOrderList()
    if self.tv then
        self.tv:reloadData()
    end
end

function acSrcxOrderListSD:disposeOther() 
    if self.resetListener then
        eventDispatcher:removeEventListener("acSrcx.refresh", self.resetListener)
        self.resetListener = nil
    end
end

function acSrcxOrderListSD:tick() 
    
end