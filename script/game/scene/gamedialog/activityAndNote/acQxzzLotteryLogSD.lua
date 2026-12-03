
acQxzzLotteryLogSD=newSmallDialog:new()

function acQxzzLotteryLogSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/acFsjnl/acFsjnlImage1")
    G_ap("boatImage/newUI2/newUI_iconFlicker")
    return nc
end

function acQxzzLotteryLogSD:dispose()
    G_rp("public/acFsjnl/acFsjnlImage1")
    G_rp("boatImage/newUI2/newUI_iconFlicker")
end

function acQxzzLotteryLogSD:initOtherParams(params)
    if params.logList then
        self.logList = params.logList
    end
end

function acQxzzLotteryLogSD:initContent()
    self:initLayer(self.contentBg)

    self.addTableViewForbidSp = true -- 增加屏蔽层
    self.tvForbidCfg = { {G_getPy(self.contentBg), G_getPy(self.contentBg)-G_getH(self.contentBg)}, 6}
end

function acQxzzLotteryLogSD:initLayer(layer)
    
    local dataList = self.logList
    local cellNum = SizeOfTable(dataList)
    local listTv = nil
    -- 显示部队列表
    local function showTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            local cellIdx = idx + 1
            local cellData = dataList[cellIdx]
            local cellHeight = self:getCellHeight(cellData)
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
            local cellData = dataList[cellIdx]
            local cellHeight = self:getCellHeight(cellData)
            if cellData then
                local bgSp = G_addScale9Sp(cell, ccp(self.conW/2, cellHeight/2), "newUI_bkg9.png", CCRect(13, 13, 2, 2), CCSizeMake(self.conW-10,cellHeight-5), {anchorCcp=ccp(0.5,0.5), childNum=1})
                local titlePic = "acFsjnl_titleBg_2.png"
                if cellData and cellData[3] and #cellData[3] > 1 then
                    titlePic = "acFsjnl_titleBg_1.png"
                end
                local titleBgSp = G_addSp(bgSp, ccp(0,G_getH(bgSp)), titlePic, {noTouch=true, anchorCcp=ccp(0,1), childNum=1})

                if cellData[3] then
                    local rwdNum = #cellData[3]
                    local tempData = cellData[3] 
                    local str = getlocal("warAirShip_getBtn_lb_1",{rwdNum})
                    if cellData[2] and cellData[2]  == 0 then
                        local weaponName, weaponScore = acQxzzVoApi:getWeaponNameAndScore(cellData[4])
                        str = getlocal("ac_qxzz_zz_title",{weaponName,weaponScore})
                        tempData = {cellData[3]}
                    end
                    G_addWrapLb(titleBgSp, ccp(10,G_getH(titleBgSp)/2), str, G_getLS(20,16), 270, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})
                    G_addWrapLb(titleBgSp, ccp(G_getW(bgSp)-10,G_getH(titleBgSp)/2), G_getDataTimeStr(cellData[1] or 0, true, false), G_getLS(20,16), 270, {anchorCcp=ccp(1,0.5), childNum=1, lbType="right", lbTypeV="center"})

                    local posXTb = G_getIconSequencePosx(1, 100, 15, 10)
                    local index = 1
                    
                    for k, v in pairs(tempData) do
                        local rd = FormatItem(v,nil,true)
                        for kk, vv in pairs(rd) do
                            local item = vv
                            if item then
                                local iconW = 80
                                local iconSp = G_addItem(bgSp, self.layerNum, ccp(posXTb[(index-1)%5+1],G_getH(bgSp)-50-100*math.floor((index-1)/5)), iconW, item, {callFun=checkTvScroll,anchorCcp=ccp(0,1),touchNum=3,isShowNum=true})
                            end
                            index = index + 1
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
    listTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.conW,self.conH-10),nil)
    listTv:setPosition(0,5)
    listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    listTv:setMaxDisToBottomOrTop(50)
    layer:addChild(listTv)

    if cellNum < 1 then
        G_addWrapLb(layer, ccp(self.conW/2,self.conH/2), getlocal("platWar_noRecord"), G_t4, 400, {anchorCcp=ccp(0.5,0.5), childNum=3, lbType="center", lbTypeV="center"})
    end
end

function acQxzzLotteryLogSD:getCellHeight(cellData)
    local cellHeight = 155
    local index = 0
    if cellData and cellData[3] then
        for k, v in pairs(cellData[3]) do
            local rd = FormatItem(v,nil,true)
            index = index + SizeOfTable(rd)
        end
        if index > 10 then
            cellHeight = 355
        elseif index > 5 then
            cellHeight = 255
        end
    end
    return cellHeight
end

