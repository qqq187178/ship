
-- 抽奖概率公示 通用面板
commonLotteryPercentSD=newSmallDialog:new()

function commonLotteryPercentSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/acBbw/acBbwImages2021")
    return nc
end

function commonLotteryPercentSD:dispose()
    G_rp("public/acBbw/acBbwImages2021")
end

function commonLotteryPercentSD:initOtherParams(params)
    if params.propList then
        self.propList = params.propList
    end
end

function commonLotteryPercentSD:initContent()
    self:initLayer(self.contentBg)

    self.addTableViewForbidSp = true -- 增加屏蔽层
    self.tvForbidCfg = { {G_getPy(self.contentBg), G_getPy(self.contentBg)-G_getH(self.contentBg)}, 6}
end

function commonLotteryPercentSD:initLayer(layer)

    local posY = self.conH
    local headerBgSp = G_addScale9Sp(layer, ccp(self.conW/2, posY), "newUI_bkg6.png", CCRect(13, 13, 2, 2), CCSizeMake(self.conW,30), {anchorCcp=ccp(0.5,1), childNum=1})

    posY = posY - G_getH(headerBgSp) - 5

    local posXTb = {60,250,445}
    local lbWidthTb = {80,240,120}
    local wordTb = {getlocal("allianceDomain_war_mem_idx"),getlocal("allianceShop_tab1"),getlocal("warAirShip_lb_talentTitle_s158_2")}
    for k,v in pairs(wordTb) do
        G_addWrapLb(headerBgSp, ccp(posXTb[k], G_getH(headerBgSp)/2), v, G_getLS(20,16), lbWidthTb[k], {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
    end
    
    local dataList = self.propList
    local cellNum = SizeOfTable(dataList)
    local function getCellHegit(index)
        local cellData = dataList[index]
        if cellData and cellData[3] ~= nil then
            return 95 + 5 + 32
        end
        return 95
    end
    local listTv = nil
    local showIdx = 1
    -- 显示部队列表
    local function showTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(self.conW, getCellHegit(idx + 1))
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local cellIdx = idx + 1
            local cellHeight = getCellHegit(cellIdx)
            local cellData = dataList[cellIdx]
            if cellData then

                if cellData[3] ~= nil then
                    local headerBgSp = G_addSp(cell, ccp(self.conW/2,cellHeight-2.5), "newUI_line2.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=1})
                    headerBgSp:setScaleX(self.conW/G_getW(headerBgSp))

                    G_addWrapLb(cell, ccp(self.conW/2,G_getPy(headerBgSp)-G_getH(headerBgSp)/2), getlocal("ac_percent_"..cellData[3]), G_getLS(20,16), self.conW-50, {anchorCcp=ccp(0.5,0.5), childNum=2, lbType="center", lbTypeV="center"})

                    showIdx = 1
                end

                local bgSp = G_addScale9Sp(cell, ccp(self.conW/2, 2.5), "newUI_bkg1.png", CCRect(13, 13, 2, 2), CCSizeMake(self.conW-10,90), {anchorCcp=ccp(0.5,0), childNum=1})
                
                local idxSp = G_addSp(bgSp, ccp(posXTb[1],G_getH(bgSp)/2-5), "ac_bbw_rank_bkg_decoration_new.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})

                G_addWrapLb(bgSp, ccp(posXTb[1],G_getH(bgSp)/2), showIdx, G_getLS(20,16), lbWidthTb[1], {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

                G_addWrapLb(bgSp, ccp(posXTb[2],G_getH(bgSp)/2), cellData[1].name.." x"..cellData[1].num, G_getLS(20,16), lbWidthTb[2], {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

                G_addWrapLb(bgSp, ccp(posXTb[3],G_getH(bgSp)/2), (cellData[2]*100).."%", G_getLS(20,16), lbWidthTb[3], {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

                showIdx =  showIdx + 1
            end

            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end

    local hd=LuaEventHandler:createHandler(showTvCallBack)
    listTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.conW,posY-5),nil)
    listTv:setPosition(0,5)
    listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    listTv:setMaxDisToBottomOrTop(50)
    layer:addChild(listTv)
end


