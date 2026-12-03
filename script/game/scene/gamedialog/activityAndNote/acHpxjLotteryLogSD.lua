
-- 海钓时光 抽奖日志
acHpxjLotteryLogSD=newSmallDialog:new()

function acHpxjLotteryLogSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/acFsjnl/acFsjnlImage1")
    G_ap("boatImage/newUI2/newUI_iconFlicker")
    return nc
end

function acHpxjLotteryLogSD:dispose()
    G_rp("public/acFsjnl/acFsjnlImage1")
    G_rp("boatImage/newUI2/newUI_iconFlicker")
end

function acHpxjLotteryLogSD:initOtherParams(params)
    if params.logList then
        self.logList = params.logList
    end
end

function acHpxjLotteryLogSD:initContent()
    self:initLayer(self.contentBg)

    self.addTableViewForbidSp = true -- 增加屏蔽层
    self.tvForbidCfg = { {G_getPy(self.contentBg), G_getPy(self.contentBg)-G_getH(self.contentBg)}, 6}
end

function acHpxjLotteryLogSD:initLayer(layer)
    
    local cellHeight = 155
    local dataList = self.logList
    local cellNum = SizeOfTable(dataList)
    local listTv = nil
    -- 显示部队列表
    local function showTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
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
            if cellData then
                local bgSp = G_addScale9Sp(cell, ccp(self.conW/2, cellHeight/2), "newUI_bkg9.png", CCRect(13, 13, 2, 2), CCSizeMake(self.conW-10,cellHeight-5), {anchorCcp=ccp(0.5,0.5), childNum=1})
                local titlePic = "acFsjnl_titleBg_2.png"
                if cellData and cellData[1] and cellData[1] > 1 then
                    titlePic = "acFsjnl_titleBg_1.png"
                end
                local titleBgSp = G_addSp(bgSp, ccp(0,G_getH(bgSp)), titlePic, {noTouch=true, anchorCcp=ccp(0,1), childNum=1})

                
                if cellData[3] then
                    local energyNum = 0
                    local rwdTb = {}
                    for k, v in pairs(cellData[3]) do
                        if v[1] == 2 then -- 能量
                            energyNum = energyNum + v[2]
                        elseif v[1] == 1 then -- 奖励
                            local tmp = FormatItem(v[2], nil, true)[1]
                            if tmp then
                                table.insert(rwdTb, tmp)
                            end
                        end
                    end
                    local rwdNum = #rwdTb
                    local wordStr = cellData[2] == 2 and getlocal("ac_hpxj_logWord2") or getlocal("ac_hpxj_logWord1",{energyNum})
                    local titleStr = getlocal("ac_hpxj_logTitle",{cellData[1], wordStr})
                    G_addWrapLb(titleBgSp, ccp(10,G_getH(titleBgSp)/2+1), titleStr, G_getLS(20,16), 300, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})

                    G_addWrapLb(titleBgSp, ccp(G_getW(bgSp)-10,G_getH(titleBgSp)/2+1), G_getDataTimeStr(cellData[4] or 0, true, false), G_getLS(20,16), 270, {anchorCcp=ccp(1,0.5), childNum=1, lbType="right", lbTypeV="center"})

                    local posXTb = G_getIconSequencePosx(1, 90, 15, rwdNum)
                    for k, v in pairs(rwdTb) do
                        local iconW = 80
                        local iconSp = G_addItem(bgSp, self.layerNum, ccp(posXTb[(k-1)%5+1],G_getH(bgSp)-50-100*math.floor((k-1)/5)), iconW, v, {callFun=checkTvScroll,anchorCcp=ccp(0,1),touchNum=3,isShowNum=true})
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
    listTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.conW,self.conH-10-60),nil)
    listTv:setPosition(0,60)
    listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    listTv:setMaxDisToBottomOrTop(50)
    layer:addChild(listTv)

    if cellNum < 1 then
        G_addWrapLb(layer, ccp(self.conW/2,self.conH/2), getlocal("platWar_noRecord"), G_t4, 400, {anchorCcp=ccp(0.5,0.5), childNum=3, lbType="center", lbTypeV="center"})
    end

    G_addWrapLb(layer, ccp(self.conW/2,30), getlocal("ac_ftyx_lottery_record_tips"), G_getLS(20,16), 400, {anchorCcp=ccp(0.5,0.5), childNum=3, lbType="center", lbTypeV="center", fColor=G_weakWarningColor})
end


