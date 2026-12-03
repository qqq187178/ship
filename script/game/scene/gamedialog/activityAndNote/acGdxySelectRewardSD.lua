-- 孤岛巡游 选择奖励小面板
acGdxySelectRewardSD=newSmallDialog:new()

function acGdxySelectRewardSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    
    return nc
end

function acGdxySelectRewardSD:disposeOther()

end

function acGdxySelectRewardSD:initOtherParams(params)
    if params then
        if params.selectCallBack then
            self.selectCallBack = params.selectCallBack
        end
    end
end

function acGdxySelectRewardSD:initContent()
    local tvY = 145
    local tvH = self.dialogHeight - tvY - 55
    self.gIdx = 1
    self.itemIdx = 1
    local chooseInfo = acGdxyVoApi:getChooseR()
    if chooseInfo then
        self.gIdx = chooseInfo[1]
        self.itemIdx = chooseInfo[2]
    end

    -- 防止点穿
    local touchBlockTop=G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, tvY+tvH), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0.5, 0), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=5})
    local touchBlockBottom=G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, tvY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0.5, 1), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=5})

    local nodeList = {}
    local acVo = acGdxyVoApi:getAcVo()
    local progList = acGdxyVoApi:getAcCfg("progList")
    for k, v in pairs(progList) do
        if v.r["gdxy"] then
            table.insert(nodeList, v)
        end
    end

    local dataList = acGdxyVoApi:getAcCfg("chooseList")
    local cellNum = #dataList
    self.cellHeight = {}
    local rowNum = 2
    local rowHeight = 100
    local function getCellHeight(index)
        local bRet = index == 1 and 60 or 85
        local cellData = dataList[index]
        if cellData then
            local tmp = FormatItem(cellData, nil, true)
            bRet = bRet + math.ceil(#tmp / rowNum) * rowHeight
            bRet = bRet + 30
        end
        return bRet
    end

    local listTv = nil
    -- 奖励内容
    local function showTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            if self.cellHeight[idx+1] == nil then
                self.cellHeight[idx+1] = getCellHeight(idx+1)
            end
            return CCSizeMake(self.conW, self.cellHeight[idx+1])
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

            local cellHeight = self.cellHeight[idx+1]
            local cellIdx = idx + 1
            local cellData = dataList[cellIdx]
            local iconW = 90
            if cellData then
                local bgSp = G_addScale9Sp(cell, ccp(self.dialogWidth/2, cellHeight), "newUI_bkg6.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth-15, cellHeight-5), {anchorCcp=ccp(0.5, 1), childNum=1})
                local titleBgSp = G_addSp(bgSp, ccp(G_getW(bgSp)/2, G_getH(bgSp)), "newUI_rankTitle"..(cellIdx>=4 and 4 or cellIdx)..".png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=1})

                G_addWrapLb(titleBgSp, ccp(G_getW(titleBgSp)/2,G_getH(titleBgSp)/2), getlocal("ac_gdxy_lb_rTitle"..cellIdx), G_getLS(20,16), 200, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

                local posY = G_getPy(titleBgSp) - G_getH(titleBgSp) - 10
                local rwdTb = FormatItem(cellData, nil, true)
                local rwdNum = #rwdTb
                local unlockNeed = 0
                if cellIdx > 1 then
                    unlockNeed = nodeList[cellIdx-1].n
                end

                local function selectReward(a, b, tag)
                    local gIdx = math.floor(tag/1000)
                    local itemIdx = tag%1000
                    if self.gIdx == gIdx and itemIdx == self.itemIdx then
                    else
                        self.gIdx = gIdx
                        self.itemIdx = itemIdx
                    end
                    local recordPoint = listTv:getRecordPoint()
                    listTv:reloadData()
                    listTv:recoverToRecordPoint(recordPoint)
                end

                local temp = math.min(rowNum, rwdNum)
                local iconBeginX = (G_getW(bgSp) - (iconW*temp) - (temp-1)*80)/2 + iconW/2
                for k, v in pairs(rwdTb) do
                    local rowIdx = math.ceil(k/temp)
                    local iconX = iconBeginX + (k%temp == 0 and 1 or 0) * 170
                    if temp == 1 then
                        iconX = iconBeginX
                    end
                    local iconSp = G_addItem(bgSp, self.layerNum, ccp(iconX, G_getH(bgSp)- (cellIdx == 1 and 105 or 135)-(rowIdx-1)*(iconW+10)), iconW, v, {callFun=checkTvScroll,anchorCcp=ccp(0.5, 0.5),touchNum=3,isShowNum=true,showFdj=true})

                    local maskSp = G_addScale9Sp(bgSp, ccp(G_getPx(iconSp), G_getPy(iconSp)), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(iconW, iconW), {anchorCcp=ccp(0.5, 0.5), childNum=3, layerNum=self.layerNum, touchNum=5, callFun=selectReward, opacity=0, tag=cellIdx*1000+k})

                    local curScore = acGdxyVoApi:getCurScore()
                    if curScore < unlockNeed then
                        maskSp:setTouchPriority(-(self.layerNum-1)*20-1)
                        maskSp:setOpacity(180)
                        G_addSp(maskSp, ccp(G_getW(maskSp)/2, G_getH(maskSp)/2), "newUI_lock2.png", {anchorCcp=ccp(0.5, 0.5), childNum=2})
                    elseif self.gIdx == cellIdx and k == self.itemIdx then
                        maskSp:setTouchPriority(-(self.layerNum-1)*20-1)
                        G_addSp(maskSp, ccp(G_getW(maskSp)/2, G_getH(maskSp)/2), "ac_gdxy_select.png", {anchorCcp=ccp(0.5, 0.5), scale=0.75, childNum=2})
                    end
                end

                -- 解锁描述
                if unlockNeed > 0 then
                    
                    G_addWrapLb(bgSp, ccp(G_getW(bgSp)/2,G_getH(bgSp)-55), getlocal("ac_gdxy_lb_unlockDesc", {unlockNeed}), G_getLS(20,16), G_getW(bgSp)-30, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center", fColor=ccc3(227, 139, 105)})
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
    listTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.dialogWidth, tvH),nil)
    listTv:setPosition(0, tvY)
    listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    listTv:setMaxDisToBottomOrTop(50)
    self.bgLayer:addChild(listTv)

    -- 按钮
    local function clickOkHandler()
        if not G_checkClickEnable() then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if self.gIdx == nil and self.itemIdx == nil then
            G_showTipsDialog(getlocal("acTycj_selectRwdPrompt"),28)
            do return end
        end
        local function requestCallBack()
            if self.selectCallBack then
                self.selectCallBack()
            end
            self:close()
        end
        acGdxyVoApi:choose(self.gIdx, self.itemIdx, requestCallBack)
    end

    local okItem,okMenu = G_addBtn(self.bgLayer, self.layerNum, ccp(self.dialogWidth/2,98), getlocal("ac_zzft_lb_btnSelect"), "newUI_btn6.png", "newUI_btn6.png", clickOkHandler, {fsize=G_getLS(20,16), anchorCcp=ccp(0.5,0.5), childNum=1,touchNum=6})

    -- 描述
    G_addWrapLb(self.bgLayer, ccp(self.dialogWidth/2, 45), getlocal("ac_gdxy_lb_chooseDesc"), G_getLS(20,16), self.dialogWidth-30, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center", fColor=ccc3(227, 139, 105)})
end