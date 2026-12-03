
-- 王者之争 3v3 奖励小界面 
trioWarRewardSD=newSmallDialog:new()

function trioWarRewardSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/acBbw/acBbwImages2021")
    G_ap("public/trioWar/trioWarEffImage1")
    G_ap("public/seaDrillWar/seaDrillWar")
    return nc
end

function trioWarRewardSD:initOtherParams(params)
    -- if params and params.list then
    --     self.teamList = trioWarVoApi:formatBattleList(params.list)
    -- end
end

function trioWarRewardSD:disposeOther()
    G_rp("public/acBbw/acBbwImages2021")
    G_rp("public/trioWar/trioWarEffImage1")
    G_rp("public/seaDrillWar/seaDrillWar")
end

function trioWarRewardSD:initContent()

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

        local fontLb = G_addWrapLb(tabItem, getCenterPoint(tabItem), getlocal("trioWar_rwdTab"..k), G_getLS(22,18), 100,{anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center"})
        tabItem.fontLb = fontLb

        smallTabTb[k] = tabItem
    end
    local tabMenu = CCMenu:createWithArray(tabArray)
    tabMenu:setPosition(ccp(0,0))
    tabMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    self.contentBg:addChild(tabMenu,1)

    onClickTab(self.tabIdx + 10)

    self.addTableViewForbidSp = true -- 增加屏蔽层
    self.tvForbidCfg = { {G_getPy(self.contentBg), G_getPy(self.contentBg)-G_getH(self.contentBg)}, 6}
end

function trioWarRewardSD:initLayer(layer,tabIdx)

    local cellWidth = self.conW
    local cellHeight = tabIdx == 1 and 95 or 115
    local dataList = tabIdx == 1 and trioWarVoApi:getRewardList() or trioWarVoApi:getCfg("rankList")
    local cellNum = SizeOfTable(dataList)

    local tvHeight = self.tvH - 5 - 15
    if tabIdx == 2 then
        tvHeight = tvHeight - 30

        local bgSp = G_addScale9Sp(layer, ccp(self.conW/2,self.tvH), "newUI_bkg6.png", CCRect(13, 13, 2, 2), CCSizeMake(520, 30), {anchorCcp=ccp(0.5,1), childNum=1})

        G_addWrapLb(bgSp, ccp(45, G_getH(bgSp)/2), getlocal("rank"), G_getLS(20,16), 115, {anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center",childNum=3})

        G_addWrapLb(bgSp, ccp(340, G_getH(bgSp)/2), getlocal("award"), G_getLS(20,16), 150, {anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center",childNum=3})
    end

    local rwdTv = nil
    local function showTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(cellWidth, cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()
            
            local cellIdx = idx + 1
            local cellData = dataList[cellIdx]
            if cellData then
                if tabIdx == 1 then
                    local function clickRewardHandler()
                        if rwdTv and rwdTv:getScrollEnable()==true and rwdTv:getIsScrolled()==false then
                            if G_checkClickEnable()==false then
                                do return end
                            else
                                base.setWaitTime=G_getCurDeviceMillTime()
                            end
                            PlayEffect(audioCfg.mouseClick)
                            if cellData.canRwd == true then
                                local function rCallBack()
                                    if self:checkLayerValid() == false then
                                        do return end
                                    end
                                    dataList = trioWarVoApi:getRewardList()
                                    cellNum = SizeOfTable(dataList)
                                    if rwdTv then
                                        rwdTv:reloadData()
                                    end
                                end
                                trioWarVoApi:requestRankReward(rCallBack,cellData.stage,cellData.day,cellData.rank)
                            end
                        end
                    end
    
                    local bgSp = G_addScale9Sp(cell, ccp(cellWidth/2,cellHeight/2), "newUI_bkg1.png", CCRect(19, 19, 2, 2), CCSizeMake(520, cellHeight-5), {anchorCcp=ccp(0.5,0.5), childNum=1, layerNum=self.layerNum, touchNum=3, callFun=clickRewardHandler})
    
                    if cellData.canRwd == true then
                        G_addOneEff(bgSp, getCenterPoint(bgSp), 10, "trioWar_eff_rwd", {anchorCcp=ccp(0.5, 0.5), delay = 0.1, scale = 2, childNum=1, blendInfo={GL_SRC_ALPHA, GL_ONE}})
                    else
                        G_addSp(bgSp, ccp(475, G_getH(bgSp)/2), "trioWar_check.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})
                    end
    
                    G_addSp(bgSp, ccp(55, G_getH(bgSp)/2), "ac_bbw_rank_bkg_decoration_new.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=3})
    
                    G_addWrapLb(bgSp, ccp(55, G_getH(bgSp)/2+3), cellData.rank or 0, G_getLS(20,16), 80, {anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center",childNum=3})
    
                    G_addWrapLb(bgSp, ccp(200, G_getH(bgSp)/2), cellData.name, G_getLS(20,16), 200, {anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center",childNum=3})
    
                    if cellData.rwd then
                        local iconWidth = 35
                        local rwdNum = #cellData.rwd
                        local posXTb = G_getIconSequencePosx(2,120,370,rwdNum)
                        for k, v in pairs(cellData.rwd) do
                            
                            local iconSp = G_addItem(bgSp, self.layerNum, ccp(posXTb[k], G_getH(bgSp)/2), iconWidth, v, {isNoBg=true,isShowNum=false,anchorCcp=ccp(0.5,0.5),childNum=3})
    
                            G_addWrapLb(bgSp, ccp(G_getPx(iconSp)+iconWidth/2+5, G_getH(bgSp)/2), v.num or 0, 20, 90, {anchorCcp=ccp(0,0.5),lbType="left",lbTypeV="center",childNum=3,fColor=G_ColorEquipGreen})
                        end
                    end
                else
                    local cellRankStr = 0
                    if cellData.rank[1] == cellData.rank[2] then
                        cellRankStr = cellData.rank[1]
                    else
                        cellRankStr = cellData.rank[1] .. "~" .. cellData.rank[2]
                    end
                    local cellBg = G_addScale9Sp(cell, ccp(cellWidth/2,cellHeight/2), "newUI_bkg1.png", CCRect(19, 19, 2, 2), CCSizeMake(520, cellHeight-5), {anchorCcp=ccp(0.5,0.5), childNum=1})
                    local bgWidth,bgHeight = G_getW(cellBg), G_getH(cellBg)
                    if idx < 3 then
                        G_addSp(cellBg,ccp(0,bgHeight/2),"seaDrillWar_rank"..(cellData.rank[1])..".png",{anchorCcp=ccp(0,0.5), childNum=1})
                    else
                        G_addSp(cellBg, ccp(45, bgHeight/2), "ac_bbw_rank_bkg_decoration_new.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})
                        G_addWrapLb(cellBg, ccp(45, bgHeight/2+5), cellRankStr, 20, 115, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
                    end

                    local rwdItem = FormatItem(cellData.item, nil, true)[1]
                    local iconSp = G_addItem(cellBg, self.layerNum, ccp(305, bgHeight/2), 80, rwdItem, {isNoBg=true,isShowNum=false,anchorCcp=ccp(0.5,0.5),childNum=3})
    
                    G_addWrapLb(cellBg, ccp(G_getPx(iconSp)+40+10, bgHeight/2), "x"..(rwdItem.num or 0), 20, 90, {anchorCcp=ccp(0,0.5),lbType="left",lbTypeV="center",childNum=3,fColor=G_ColorEquipGreen})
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
    rwdTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.conW,tvHeight),nil)
    rwdTv:setPosition(0,15)
    rwdTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    rwdTv:setMaxDisToBottomOrTop(50)
    layer:addChild(rwdTv)

    if cellNum <= 0 then
        G_addWrapLb(layer, ccp(self.conW/2, tvHeight/2+15), getlocal("ac_sykt_myklqdjl"), G_t4, 200, {anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center",childNum=3})
    end
end



