
-- 活动 天外来敌 抗击记录
acTwldRecordSD=newSmallDialog:new()

function acTwldRecordSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/acFsjnl/acFsjnlImage1")
    G_ap("boatImage/newUI2/newUI_iconFlicker")
    return nc
end

function acTwldRecordSD:initOtherParams(params)
end

function acTwldRecordSD:disposeOther()
    G_rp("public/acFsjnl/acFsjnlImage1")
    G_rp("boatImage/newUI2/newUI_iconFlicker")
end

function acTwldRecordSD:initContent()

    local tvLayerTb = {}
    local tabNum = 2
    self.tvH = self.conH - 60
    self.tabIdx = 1

    local function initHandler(k)
        if tvLayerTb[k] == nil then
            local layer = CCLayer:create()
            layer:setContentSize(CCSizeMake(self.conW,self.tvH))
            layer:setAnchorPoint(ccp(0,0))
            layer:setPosition(-9999,5)
            layer:setVisible(false)
            self.contentBg:addChild(layer)
            tvLayerTb[k] = layer
            self:initLayer(layer,k)
        end
    end

    local smallTabTb = {}
    local function onClickTab(tag)
        PlayEffect(audioCfg.mouseClick)
        local tabIdx = tag-10
        for k,v in pairs(smallTabTb) do
            if v:getTag()==(tabIdx+10) then
                v:setEnabled(false)
                self.tabIdx=tabIdx
                v.fontLb:setColor(G_ColorWhite)
            else
                v:setEnabled(true)
                v.fontLb:setColor(G_ColorGray2)
            end
        end
        initHandler(tabIdx)
        for k,v in pairs(tvLayerTb) do
            if k==tabIdx then
                v:setPositionX(0)
                v:setVisible(true)
            else
                v:setPositionX(-99999)
                v:setVisible(false)
            end
        end
    end

    local pic1,pic2="newUI_tab_gold_1.png","newUI_tab_gold_2.png"
    local posXTb = G_getIconSequencePosx(2,(self.conW-8)/tabNum,self.conW/2,tabNum)
    local tabArray = CCArray:create()
    for k = 1, tabNum, 1 do
        local tabItem = CCMenuItemImage:create(pic1, pic2, pic2)
        tabItem:registerScriptTapHandler(onClickTab)
        tabItem:setPosition(posXTb[k],self.conH-25)
        tabItem:setTag(k+10)
        tabItem:setEnabled(k~=self.tabIdx)
        tabArray:addObject(tabItem)

        local fontLb = G_addWrapLb(tabItem, getCenterPoint(tabItem), getlocal("ac_twld_recordTab"..k), G_getLS(22,18), 240,{anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center"})
        tabItem.fontLb = fontLb

        smallTabTb[k] = tabItem
    end
    local tabMenu = CCMenu:createWithArray(tabArray)
    tabMenu:setPosition(ccp(0,0))
    tabMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    self.contentBg:addChild(tabMenu,1)

    onClickTab(self.tabIdx + 10)

    G_addWrapLb(self.contentBg, ccp(self.dialogWidth/2,25), getlocal("ac_ftyx_lottery_record_tips"), G_getLS(22,18), 500, {anchorCcp=ccp(0.5,0.5), childNum=3, lbType="center", lbTypeV="center", fColor=G_weakWarningColor})

    self.addTableViewForbidSp = true -- 增加屏蔽层
    self.tvForbidCfg = { {G_getPy(self.contentBg), G_getPy(self.contentBg)-G_getH(self.contentBg)}, 6}
end

function acTwldRecordSD:initLayer(layer,tabIdx)

    local tvHeight = self.tvH - 5 - 50
    local dataList = tabIdx == 1 and acTwldVoApi:getLotteryLogList() or acTwldVoApi:getCoreLogList()
    local cellNum = SizeOfTable(dataList)
    local listTv = nil
    -- 显示部队列表
    local function showTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            local cellIdx = idx + 1
            local cellData = dataList[cellIdx]
            local cellHeight = 155
            if cellData and cellData.r and #cellData.r > 5 then
                cellHeight = 255
            end
            return CCSizeMake(self.conW, cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local cellIdx = idx + 1
            local cellData = dataList[cellIdx]
            if cellData then

                local function checkTvScroll()
                    if listTv and listTv:getScrollEnable()==true and listTv:getIsScrolled()==false then
                        return true
                    else
                        return false
                    end
                end

                local cellHeight = 155
                if cellData.r and #cellData.r > 5 then
                    cellHeight = 255
                end

                local bgSp = G_addScale9Sp(cell, ccp(self.conW/2, cellHeight/2), "newUI_bkg9.png", CCRect(13, 13, 2, 2), CCSizeMake(self.conW-10,cellHeight-5), {anchorCcp=ccp(0.5,0.5), childNum=1})

                local titlePic = "acFsjnl_titleBg_1.png"
                if tabIdx == 1 and cellData.num == 1 then
                    titlePic = "acFsjnl_titleBg_2.png"
                end
                
                local titleBgSp = G_addSp(bgSp, ccp(0,G_getH(bgSp)), titlePic, {noTouch=true, anchorCcp=ccp(0,1), childNum=1})

                local btnStr = getlocal("ac_twld_recordDesc")
                if tabIdx == 1 then
                    btnStr = cellData.num == 1 and getlocal("ac_twld_btnLottery",{1}) or getlocal("ac_twld_btnLottery",{10})
                end

                if cellData.r then
                    local rwdNum = #cellData.r
                    G_addWrapLb(titleBgSp, ccp(10,G_getH(titleBgSp)/2), btnStr, G_getLS(20,16), 270, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})
                    G_addWrapLb(titleBgSp, ccp(G_getW(bgSp)-10,G_getH(titleBgSp)/2), G_getDataTimeStr(cellData.time or 0, true, false), G_getLS(20,16), 270, {anchorCcp=ccp(1,0.5), childNum=1, lbType="right", lbTypeV="center"})

                    local posXTb = G_getIconSequencePosx(1, 100, 15, 5)
                    for k, v in pairs(cellData.r) do
                        local item = v
                        if item then
                            local iconW = 80
                            local iconSp = G_addItem(bgSp, self.layerNum, ccp(posXTb[(k-1)%5+1],G_getH(bgSp)-50-100*math.floor((k-1)/5)), iconW, item, {callFun=checkTvScroll,anchorCcp=ccp(0,1),touchNum=3,isShowNum=true})
                        end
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

    local hd=LuaEventHandler:createHandler(showTvCallBack)
    listTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.conW,tvHeight),nil)
    listTv:setPosition(0,50)
    listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    listTv:setMaxDisToBottomOrTop(50)
    layer:addChild(listTv)

    if cellNum < 1 then
        G_addWrapLb(layer, ccp(self.conW/2,self.conH/2), getlocal("platWar_noRecord"), G_t4, 400, {anchorCcp=ccp(0.5,0.5), childNum=3, lbType="center", lbTypeV="center"})
    end
end



