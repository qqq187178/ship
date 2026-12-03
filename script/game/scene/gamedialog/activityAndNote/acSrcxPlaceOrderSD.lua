acSrcxPlaceOrderSD=newSmallDialog:new()

function acSrcxPlaceOrderSD:new()
    local nc={
        
    }
    setmetatable(nc,self)
    self.__index=self
    return nc
end

-- 初始化内容，继承之后重写这个方法就行
function acSrcxPlaceOrderSD:initContent()
    base:addNeedRefresh(self)
    local bgWidth = self.bgLayer:getContentSize().width
    local bgHeight = self.bgLayer:getContentSize().height
    G_addScale9Sp(self.bgLayer, ccp(bgWidth/2, bgHeight), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(bgWidth, 195), {childNum = 10,anchorCcp = ccp(0.5,1), opacity = 0, priority = -(self.layerNum-1)*20-9, callFun = function()end})

    -- 底图
    G_addSp(self.bgLayer, ccp(bgWidth*0.5, bgHeight-50), "acSrcx_sdBg.png", {anchorCcp=ccp(0.5, 1), childNum=1})

    if self.closeBtn and G_isNull(self.closeBtn) == false then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-10)
    end

    local vo = acSrcxVoApi:getAcVo()
	local cfg = vo.acCfg
    local itemData = cfg.itemList[self.dataTb.dayIdx][self.dataTb.itemKey]
    self.itemData = itemData
    local rItem = FormatItem(itemData.r)[1]
    G_addItem(self.bgLayer, self.layerNum, ccp(40, self.dialogHeight - 115), 85, rItem, {anchorCcp = ccp(0,0.5),isShowNum=true,touchNum=10,showFdj=true})
    local tBuyNum = tonumber(vo.orderFData[self.dataTb.itemKey])  or 0
    G_addLb(self.bgLayer, ccp(140, bgHeight - 95), getlocal("acSrcx_lb1",{tBuyNum}), G_getLS(20,16), {anchorCcp=ccp(0, 0.5),fColor=G_ColorGreen}) --已拼
    if itemData.limit then
        local pBuyNum = vo.orderLimitTb[self.dataTb.itemKey] or 0
        local lbLimit = G_addLb(self.bgLayer, ccp(140, bgHeight - 120), getlocal("acSrcx_lb2",{itemData.limit - pBuyNum}), G_getLS(20,16), {anchorCcp=ccp(0, 0.5)}) --限购
        if pBuyNum >= itemData.limit then
            lbLimit:setColor(G_ColorRed)
        end
    end
    -- local cLb1 = G_addLb(self.bgLayer, ccp(140, bgHeight - 145), rItem.name, G_getLS(20,16), {anchorCcp=ccp(0, 0.5),fColor=G_ColorGreen}) --原价

    local function buyFunc2()
        local function sureFunc()
            self.dataTb.callBack(1)
            self:closeNew()
        end
        
        -- local keyName = "acSrcx"
        -- local function secondTipFunc(sbFlag)
        --     local sValue=base.serverTime .. "_" .. sbFlag
        --     G_changePopFlag(keyName,sValue)
        -- end
        -- if G_isPopBoard(keyName) then
        --     G_showSecondConfirm(self.layerNum+1,true,true,getlocal("dialog_title_prompt"),getlocal("championshipWar_second_tip_des",{itemData.price2}),true,sureFunc,secondTipFunc)
        -- else
        --     sureFunc()
        -- end

        G_checkGem(self.itemData.price2,getlocal("championshipWar_second_tip_des",{self.itemData.price2}),self.layerNum+1,sureFunc)

    end
    local btnBuy, buyMenu = G_addBtn(self.bgLayer, self.layerNum, ccp(self.dialogWidth-85, self.dialogHeight - 128), getlocal("acSrcx_lb5"), "newUI_btn5.png", "newUI_btn5.png", buyFunc2, {anchorCcp=ccp(0.5,0.5),scale=0.9,fsize=G_getLS(20,18)/0.9,touchNum=10})
    local costlb2 = G_addLb(self.bgLayer, ccp(buyMenu:getPositionX()+5, buyMenu:getPositionY()+40), itemData.price2, 20, {anchorCcp=ccp(0, 0.5)})
    G_addSp(costlb2, ccp(0,G_getH(costlb2)/2),"IconGold.png",{anchorCcp=ccp(1,0.5),childNum = 3})

    --同道具其他人发起的拼单
    local dBg = G_addScale9Sp(self.bgLayer, ccp(bgWidth/2, 20), "newUI_bkg9.png", CCRect(14, 14, 1, 1), CCSizeMake(bgWidth-15, bgHeight-210), {childNum = 1,anchorCcp = ccp(0.5,0)})
    local function realSwitchSubTab(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data then
            acSrcxVoApi:updateData(sData.data)
            if sData.data.list and #sData.data.list > 0 then
                self.orderList = G_clone(sData.data.list)
                local function sortAsc(a, b)
                    return tonumber(a[3]) < tonumber(b[3])
                end
                table.sort(self.orderList,sortAsc)
                self.timeLbTb = {}
                --可购买道具的列表
                local cellH = 110
                local function callFun(cell,idx,cellH)
                    self:tvHandler(cell,idx,cellH)
                end
                local function callFun2(isMoved)
                    self.isMoved = isMoved
                end
                self.tv = G_addTv2(dBg, ccp(10,10), self.layerNum, CCSizeMake(G_getW(dBg)-20, G_getH(dBg)-50), callFun, callFun2, cellH, #sData.data.list, {touchNum = 9,anchorPoint=ccp(0,0),childNum=9})
                G_addLb(dBg, ccp(10,G_getH(dBg)-5), getlocal("acSrcx_lb8"), G_getLS(20,16), {anchorCcp=ccp(0, 1)})
            else
                G_addWrapLb(dBg, getCenterPoint(dBg), getlocal("acSrcx_lb6"), G_getLS(20,16), 520,{anchorCcp = ccp(0.5, 0.5),lbType="center"})
            end
        end
    end
    socketHelper:srcx_get(self.dataTb.itemKey,nil,realSwitchSubTab)
end

function acSrcxPlaceOrderSD:tvHandler(cell,idx,cellH)
    if self.orderList and self.orderList[idx + 1] then
        local cellData = self.orderList[idx + 1]
        local cutLine = G_addSp(cell, ccp(260,0),"acSrcx_cutline1.png",{anchorCcp=ccp(0.5,0),childNum = 3})

        local headBgY = 60
        G_addSp(cell, ccp(10 + 75/2,headBgY),"iconBg_gray.png",{scale=0.7,anchorCcp=ccp(0.5,0.5),childNum = 1})

        local params = {}
        params.posX = 10 + 75/2
        params.posY = headBgY
        params.headWidth = 80
        params.parent = cell
        params.pic = cellData[5]
        params.border = ""
        params.add = ""
        G_addPhotoCommon(params, true, 3)


        local timeLb = G_addLb(cell, ccp(110,58), getlocal("costTime1",{G_getTimeStr(math.max(cellData[3] - base.serverTime,0))}), G_getLS(20,16), {anchorCcp=ccp(0, 0.5)})
        self.timeLbTb[idx + 1] = timeLb

        G_addLb(cell, ccp(timeLb:getPositionX(), timeLb:getPositionY() + G_getH(timeLb)/2+5), cellData[4], G_getLS(20,16), {anchorCcp=ccp(0, 0)})

        local function buyFunc2()
            if cellData[3] < base.serverTime then
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("acSrcx_lb9"), 30)
                return
            end

            local function joinFunc()
                self.dataTb.callBack(2,self.orderList[idx + 1][1])
                self:closeNew()
            end
            G_checkGem(self.itemData.price2,getlocal("championshipWar_second_tip_des",{self.itemData.price2}),self.layerNum+1,joinFunc)
        end
        G_addBtn(cell, self.layerNum, ccp(425,45), getlocal("acSrcx_lb11"), "newUI_btn4.png", "newUI_btn4.png", buyFunc2, {anchorCcp=ccp(0.5,0.5),scale=0.9,fsize=G_getLS(20,18)/0.9,touchNum=10})
        local costlb2 = G_addLb(cell, ccp(413,90), self.itemData.price2, 20, {anchorCcp=ccp(0.5, 0.5)})
        G_addSp(costlb2, ccp(G_getW(costlb2),G_getH(costlb2)/2),"IconGold.png",{anchorCcp=ccp(0,0.5),childNum = 3})
    end
end

function acSrcxPlaceOrderSD:disposeOther() 
    self.timeLbTb = nil
    self.orderList = nil
    base:removeFromNeedRefresh(self)
end

function acSrcxPlaceOrderSD:tick() 
    if self.timeLbTb and self.orderList then
        for k, v in pairs(self.timeLbTb) do
            v:setString(getlocal("costTime1",{G_getTimeStr(math.max(self.orderList[k][3] - base.serverTime,0))}))
        end
    end
end