
--抽奖日志
acBzldLogSD=newSmallDialog:new()

function acBzldLogSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    return nc
end

function acBzldLogSD:dispose()
end

function acBzldLogSD:initOtherParams(params)
    if params.logList then
        self.logList = params.logList
        self.rdList = {}
        local keyTb = {}
        for k, v in pairs(self.logList) do --合并奖励
            if v[2] then
                for k2, v2 in pairs(v[2]) do
                    local rd = FormatItem(v2,nil,true)
                    for k3, v3 in pairs(rd) do
                        if not self.rdList[k] then
                            self.rdList[k] = {}
                            keyTb[k] = {}
                        end
                        if not keyTb[k][v3.key .. "_" .. v3.type] then
                            keyTb[k][v3.key .. "_" .. v3.type] = v3.num
                            table.insert(self.rdList[k], v3)
                        else
                            keyTb[k][v3.key .. "_" .. v3.type] = keyTb[k][v3.key .. "_" .. v3.type] + v3.num
                        end
                    end
                end
            end
        end
        for k,v in pairs(self.rdList) do
            for k2,v2 in pairs(v) do
                v2.num = keyTb[k][v2.key .. "_" .. v2.type]
            end
        end
    end
    self.tTitle = params.cellTitle
end

function acBzldLogSD:initContent()
    self:initLayer(self.contentBg)

    self.addTableViewForbidSp = true -- 增加屏蔽层
    self.tvForbidCfg = { {G_getPy(self.contentBg), G_getPy(self.contentBg)-G_getH(self.contentBg)}, 6}
end

function acBzldLogSD:initLayer(layer)
    
    -- local dataList = self.rdList
    local cellNum = SizeOfTable(self.rdList)
    local listTv = nil
    -- 显示部队列表
    local function showTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            local cellIdx = idx + 1
            local cellData = self.rdList[cellIdx]
            local cellHeight = 155
            if cellData then
                if #cellData > 5 then
                    cellHeight = 255
                end
            end
            return CCSizeMake(self.conW, cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local function checkTvScroll()
                if listTv and listTv:getScrollEnable()==true and listTv:getIsScrolled()==false then
                    return true
                else
                    return false
                end
            end

            local cellIdx = idx + 1
            local cellData = self.rdList[cellIdx]
            local sdata = self.logList[cellIdx]
            local cellHeight = 155
            if cellData then
                if #cellData > 5 then
                    cellHeight = 255
                end
            end
            if cellData then
                local bgSp = G_addScale9Sp(cell, ccp(self.conW/2, cellHeight/2), "newUI_bkg9.png", CCRect(13, 13, 2, 2), CCSizeMake(self.conW-10,cellHeight-5), {anchorCcp=ccp(0.5,0.5), childNum=1})
                local titlePic = "acFsjnl_titleBg_2.png"
                if cellData and cellData and sdata[1] > 1 then
                    titlePic = "acFsjnl_titleBg_1.png"
                end
                local titleBgSp = G_addSp(bgSp, ccp(0,G_getH(bgSp)), titlePic, {noTouch=true, anchorCcp=ccp(0,1), childNum=1})

                if cellData then
                    local rwdNum = #cellData
                    local title = "ac_qbqq_draw_btn"
                    if self.tTitle then
                        title = self.tTitle
                    end
                    G_addWrapLb(titleBgSp, ccp(10,G_getH(titleBgSp)/2), getlocal(title,{sdata[1] or 0}), G_getLS(20,16), 270, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})
                    G_addWrapLb(titleBgSp, ccp(G_getW(bgSp)-10,G_getH(titleBgSp)/2), G_getDataTimeStr(sdata[3] or 0, true, false), G_getLS(20,16), 270, {anchorCcp=ccp(1,0.5), childNum=1, lbType="right", lbTypeV="center"})

                    local posXTb = G_getIconSequencePosx(1, 100, 15, 5)
                    -- local rlist = FormatItem(cellData[1],nil,true)
                    local index= 1
                    for k, v in pairs(cellData) do
                        local iconW = 80
                        local iconSp = G_addItem(bgSp, self.layerNum, ccp(posXTb[(index-1)%5+1],G_getH(bgSp)-50-100*math.floor((index-1)/5)), iconW, v, {callFun=checkTvScroll,anchorCcp=ccp(0,1),touchNum=3,isShowNum=true})
                        index = index + 1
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
    listTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.conW,self.conH-10),nil)
    listTv:setPosition(0,5)
    listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    listTv:setMaxDisToBottomOrTop(50)
    layer:addChild(listTv)

    if cellNum < 1 then
        G_addWrapLb(layer, ccp(self.conW/2,self.conH/2), getlocal("platWar_noRecord"), G_t4, 400, {anchorCcp=ccp(0.5,0.5), childNum=3, lbType="center", lbTypeV="center"})
    end
end


