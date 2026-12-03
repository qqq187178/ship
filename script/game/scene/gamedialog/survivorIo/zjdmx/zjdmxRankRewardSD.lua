zjdmxRankRewardSD=newSmallDialog:new()

zjdmxRankRewardSD=newSmallDialog:new()

function zjdmxRankRewardSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self


    return nc
end

function zjdmxRankRewardSD:disposeOther()
end

function zjdmxRankRewardSD:initOtherParams(params)

end

function zjdmxRankRewardSD:initContent()
    self.bgLayer:setOpacity(0)
    self.closeBtnItem:setVisible(false)
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    if self.titleBg then
        self.titleBg:setVisible(false)
    end
    local function closePanel()
        self:close()
    end
    local touchBg = G_addScale9Sp(self.bgLayer, ccp(G_SW /2,G_SH/2), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_SW, G_SH), {childNum = 1, layerNum=self.layerNum, anchorCcp = ccp(0.5, 0.5), opacity = 0, touchNum=3, callFun = closePanel})
    local mw,mh = 554,782
    local cfg = zjdmxVoApi:getCfg()

    local bg = G_addScale9Sp(self.bgLayer, ccp(G_SW /2,G_SH*0.5), "zjdmx_panel_bkg2.png", CCRect(5,55, 1, 1), CCSizeMake(mw,mh), { anchorCcp = ccp(0.5,0.5), layerNum=self.layerNum, touchNum=4, callFun=function()end})
    local titleBg = G_addSp(bg,ccp(mw / 2,G_getH(bg) + 4),"zjdmx_panel_title_bkg.png",{anchorCcp = ccp(0.5,1)})
    local tlb = G_addWrapLb(titleBg,getCenterPoint(titleBg),getlocal("activity_fightRank_rankReward"),G_getLS(22,20),G_getW(titleBg), {anchorCcp=ccp(0.5,0.5), lbType="center"})
    self.bg = bg

    local closeFunc = function()
        self:close()
    end
    G_addSp(titleBg,ccp(mw - 14,G_getH(titleBg) - 4),"zjdmx_panel_close.png",{callFun = closeFunc,layerNum = self.layerNum ,anchorCcp=ccp(1,1), touchNum=5})

    local descBkg = G_addSp(bg,ccp(mw*0.5,mh-45),"zjdmx_rank_descBkg.png",{anchorCcp = ccp(0.5,1)})
    G_addLb(descBkg,ccp(50, G_getH(descBkg)*0.5),getlocal("rank"),G_getLS(20,18), {anchorCcp=ccp(0.5,0.5), fColor=ccc3(37,57,64)})
    G_addLb(descBkg,ccp(300, G_getH(descBkg)*0.5),getlocal("award"),G_getLS(20,18), {anchorCcp=ccp(0.5,0.5), fColor=ccc3(37,57,64)})
    local rankList = zjdmxVoApi:getCfg().rankList

    local cellWidth = 530
    local cellHeight = 88
    -- 显示部队列表
    local function showStoneTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return #rankList
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(cellWidth,cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local cellIdx = idx+1
            local backSprite=G_addScale9Sp(cell, ccp(22, cellHeight), "zjdmx_rank_rewardCellBkg.png", CCRect(5,55, 1, 1), CCSizeMake(530,82), { anchorCcp = ccp(0,1)})
            local bgWidth = backSprite:getContentSize().width
            local bgHeight = backSprite:getContentSize().height

            local cfg = rankList[cellIdx]
            local rankStr = cfg.rank[2] and cfg.rank[1].."-"..cfg.rank[2] or cfg.rank[1]
            G_addLb(backSprite,ccp(50, bgHeight*0.5),rankStr,20, {anchorCcp=ccp(0.5,0.5), isBold=true, fColor=ccc3(37,57,64)})

            local rdList = FormatItem(cfg.re, true, true)
            for k,v in pairs(rdList) do
                G_addItem(backSprite, self.layerNum, ccp(100+(k-1)*70,bgHeight*0.5), 65, v, {showFdj=true,anchorCcp=ccp(0,0.5),touchNum=6, childNum=2,isShowNum=true})
            end
            
            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end
    local hd1= LuaEventHandler:createHandler(showStoneTvCallBack)
    local listTv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(cellWidth,mh-110),nil)
    listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    listTv:setAnchorPoint(ccp(0,0))
    listTv:setPosition(0, 20)
    listTv:setMaxDisToBottomOrTop(80)
    self.bg:addChild(listTv)
end

