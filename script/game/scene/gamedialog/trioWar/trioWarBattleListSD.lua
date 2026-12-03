
-- 王者之争 3v3 挑战列表界面 
trioWarBattleListSD=newSmallDialog:new()

function trioWarBattleListSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/trioWar/trioWarEffImage2")
    G_ap("public/trioWar/trioWarEffImage3")
    return nc
end

function trioWarBattleListSD:initOtherParams(params)
end

function trioWarBattleListSD:disposeOther()
    G_rp("public/trioWar/trioWarEffImage2")
    G_rp("public/trioWar/trioWarEffImage3")
end

function trioWarBattleListSD:refreshTeamList()
    local list = trioWarVoApi:getBattleList(trioWarVoApi:getTeamId())
    self.teamList = trioWarVoApi:formatBattleList(list)
    self.tvNum = SizeOfTable(self.teamList)
end

function trioWarBattleListSD:initContent()

    self:refreshTeamList()
    self:initLayer(self.contentBg)

    self.addTableViewForbidSp = true -- 增加屏蔽层
    self.tvForbidCfg = { {G_getPy(self.contentBg), G_getPy(self.contentBg)-G_getH(self.contentBg)}, 6}
end

function trioWarBattleListSD:initLayer(layer)

    local posXTb = {50, 170, 295, 385}
    local widthTb = {90, 150, 90, 80}
    local wordTb = {getlocal("rank"),getlocal("trioWar_teamNameWord"),getlocal("city_info_power"),getlocal("serverwar_point"),}
    local headerSp = G_addScale9Sp(layer, ccp(self.conW/2,self.conH-5), "newUI_bkg6.png", CCRect(11, 11, 1, 1), CCSizeMake(520, 40), {anchorCcp=ccp(0.5,1), childNum=1, touchNum=6, layerNum=self.layerNum, callFun=function()end})

    for i = 1, 4, 1 do
        G_addWrapLb(headerSp, ccp(posXTb[i], G_getH(headerSp)/2), wordTb[i], G_getLS(20,16), widthTb[i],{anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center",childNum=1})
    end

    local cellWidth = self.conW
    local cellHeight = 95
    self.tvNum = SizeOfTable(self.teamList)
    -- 显示部队列表
    local function showTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return self.tvNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(cellWidth, cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()
            
            local cellIdx = idx + 1
            local cellData = self.teamList[cellIdx]
            if cellData then

                local bgSp = G_addScale9Sp(cell, ccp(cellWidth/2,cellHeight/2), "newUI_bkg1.png", CCRect(19, 19, 2, 2), CCSizeMake(G_getW(headerSp), cellHeight-5), {anchorCcp=ccp(0.5,0.5), childNum=1})

                local rank = cellData.rank or 0
                local rankStr = rank < 1 and getlocal("dimensionalWar_out_of_rank") or rank
                G_addWrapLb(bgSp, ccp(posXTb[1], G_getH(bgSp)/2), rankStr, G_getLS(20,16), widthTb[1], {anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center",childNum=1})

                G_addWrapLb(bgSp, ccp(posXTb[2], G_getH(bgSp)/2), cellData.name, G_getLS(20,16), widthTb[2], {anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center",childNum=1})

                G_addWrapLb(bgSp, ccp(posXTb[3], G_getH(bgSp)/2), FormatNumber(cellData.power), G_getLS(20,16), widthTb[3],{anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center",childNum=1})

                G_addWrapLb(bgSp, ccp(posXTb[4], G_getH(bgSp)/2), cellData.score, G_getLS(20,16), widthTb[4],{anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center",childNum=1,fColor=G_newYellowColor})

                if cellData.isOver == false then
                    local function clickBtnHandler()
                        if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                            if G_checkClickEnable()==false then
                                do return end
                            else
                                base.setWaitTime=G_getCurDeviceMillTime()
                            end
                            PlayEffect(audioCfg.mouseClick)
                            local function confirm()
                                local function battleCallBack(battleDetail)
                                    local resultData = trioWarVoApi:formatBattleResultData(battleDetail)
                                    trioWarVoApi:showBattleResultSD(self.layerNum+1,self,resultData)
                                end
                                trioWarVoApi:battleHander(battleCallBack,cellData.idx)
                                self:close()    
                            end
                            G_showSureAndCancle2(self.layerNum+1,getlocal("trioWar_prompt4"),confirm)
                        end
                    end
                
                    local btnItem, btnMenu = G_addBtn(bgSp, self.layerNum, ccp(0,0), nil, "trioWar_battle.png", "trioWar_battle.png", clickBtnHandler, {useBtn6=true, anchorCcp=ccp(0.5,0.5), childNum=3, touchNum=3, fsize=G_getLS(20,16), scale=0.55})
                    btnItem:setPosition(475, G_getH(bgSp)/2)
                else
                    G_addWrapLb(bgSp, ccp(475, G_getH(bgSp)/2), getlocal("trioWar_battleOver"), G_getLS(20,16), 80,{anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center",childNum=1})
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
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.conW,G_getPy(headerSp)-G_getH(headerSp)-5-100),nil)
    self.tv:setPosition(0,100)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setMaxDisToBottomOrTop(50)
    layer:addChild(self.tv)

    self:initRefreshBtn()
end

function trioWarBattleListSD:initRefreshBtn()

    if self:checkLayerValid() == false then
        do return end
    end

    if G_isNull(self.refreshBtnMenu) == false then
        self.refreshBtnMenu:removeFromParentAndCleanup(true)
        self.refreshBtnMenu = nil
    end

    local function clickBtnHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local function rCallBack()
            G_showTipsDialog(getlocal("alliance_successfulOperation"))
            self:refreshTeamList()
            self.tv:reloadData()  
            self:initRefreshBtn()         
        end
        trioWarVoApi:requestRefreshList(rCallBack)
    end

    local btnPic, btnStr = "newUI_btn5.png", getlocal("dailyTaskFlush")
    local costGems = trioWarVoApi:getRefreshCostGems()
    if costGems == 0 then
        btnPic = "newUI_btn6.png"
        btnStr = getlocal("heroTrial_point_refresh")
    end

    local btnItem, btnMenu = G_addBtn(self.contentBg, self.layerNum, ccp(0,0), btnStr, btnPic, btnPic, clickBtnHandler, {useBtn6=true, anchorCcp=ccp(0.5,0.5), childNum=3, touchNum=6, fsize=G_getLS(20,16)})
    btnItem:setPosition(self.conW/2, 40)

    if costGems > 0 then
        local costSp = G_addSp(btnItem, ccp(G_getW(btnItem)/2-10,G_getH(btnItem)+15), "IconGold.png", {noTouch=true, anchorCcp=ccp(1,0.5), childNum=1})
        G_addLb(btnItem, ccp(G_getPx(costSp)+5,G_getPy(costSp)), costGems, 20, {anchorCcp=ccp(0,0.5), childNum=10, lbType="left", lbTypeV="center", fColor=playerVoApi:getGems()<costGems and G_ColorRedFlower or G_ColorWhite})
    end

    self.refreshBtnMenu = btnMenu
end



