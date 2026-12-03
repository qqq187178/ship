
-- 幸运密码 抽奖日志
acXymmLogSD=newSmallDialog:new()

function acXymmLogSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/acFsjnl/acFsjnlImage1")
    G_ap("boatImage/newUI2/newUI_iconFlicker")
    return nc
end

function acXymmLogSD:dispose()
    G_rp("public/acFsjnl/acFsjnlImage1")
    G_rp("boatImage/newUI2/newUI_iconFlicker")
end

function acXymmLogSD:initOtherParams(params)
    if params.logList then
        self.logList = params.logList
    end
end

function acXymmLogSD:initContent()
    self:initLayer(self.contentBg)

    self.addTableViewForbidSp = true -- 增加屏蔽层
    self.tvForbidCfg = { {G_getPy(self.contentBg), G_getPy(self.contentBg)-G_getH(self.contentBg)}, 6}
end

function acXymmLogSD:initLayer(layer)
    
    local dataList = acXymmVoApi:formatLogData(self.logList)
    local cellNum = SizeOfTable(dataList)
    local listTv = nil
    -- 显示部队列表
    local function showTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            local cellIdx = idx + 1
            local cellData = dataList[cellIdx]
            local cellHeight = 42 + 100 * math.ceil(cellData.rwdNum/5)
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
            local cellHeight = 42 + 100 * math.ceil(cellData.rwdNum/5)
            if cellData then
                local bgSp = G_addScale9Sp(cell, ccp(self.conW/2, cellHeight/2), "newUI_bkg9.png", CCRect(13, 13, 2, 2), CCSizeMake(self.conW-10,cellHeight-5), {anchorCcp=ccp(0.5,0.5), childNum=1})
                local titlePic = "acFsjnl_titleBg_2.png"
                if cellData.lotteryNum > 1 then
                    titlePic = "acFsjnl_titleBg_1.png"
                end
                local titleBgSp = G_addSp(bgSp, ccp(0,G_getH(bgSp)), titlePic, {noTouch=true, anchorCcp=ccp(0,1), childNum=1})

                if cellData.rwd then
                    local logTypeStr = cellData.lotteryNum > 1 and getlocal("acXymm_logType2") or getlocal("acXymm_logType1")
                    G_addWrapLb(titleBgSp, ccp(10,G_getH(titleBgSp)/2), logTypeStr, G_getLS(20,16), 270, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})
                    G_addWrapLb(titleBgSp, ccp(G_getW(bgSp)-10,G_getH(titleBgSp)/2), G_getDataTimeStr(cellData.time or 0, true, false), G_getLS(20,16), 270, {anchorCcp=ccp(1,0.5), childNum=1, lbType="right", lbTypeV="center"})

                    local posXTb = G_getIconSequencePosx(2, 100, G_getW(bgSp)/2, 5)
                    for k, v in pairs(cellData.rwd) do
                        local iconW = 80
                        local iconSp = G_addItem(bgSp, self.layerNum, ccp(posXTb[(k-1)%5+1],G_getH(bgSp)-32-55-100*math.floor((k-1)/5)), iconW, v, {callFun=checkTvScroll,anchorCcp=ccp(0.5,0.5),touchNum=3,isShowNum=false})

                        G_addWrapLb(bgSp, ccp(G_getPx(iconSp)+iconW/2-3,G_getPy(iconSp)-iconW/2), "x"..v.num, 20, iconW, {anchorCcp=ccp(1,0), childNum=4, lbType="right", lbTypeV="bottom"})

                        if v.acXymmFlag ~= nil then
                            G_addSp(bgSp, ccp(G_getPx(iconSp)+iconW/2,G_getPy(iconSp)+iconW/2), "acXymm_flag"..v.acXymmFlag..".png", {noTouch=true, anchorCcp=ccp(1,1), childNum=15, scale=0.65})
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


