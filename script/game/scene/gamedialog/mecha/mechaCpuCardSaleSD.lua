
-- 灭世机甲 cpu芯片分解小面板
mechaCpuCardSaleSD=newSmallDialog:new()

function mechaCpuCardSaleSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.attIndexList = {} -- 当前选择的属性排序
    nc.filterColorList = {} -- 当前选择的品质筛选

    return nc
end

function mechaCpuCardSaleSD:dispose()

end

function mechaCpuCardSaleSD:initOtherParams(params)
    if params.operateCallBack then
        self.operateCallBack = params.operateCallBack
    end
end

function mechaCpuCardSaleSD:initContent()
    local btnY = 40

    -- 芯片录入一个buff的描述
    local acVo = activityVoApi:getActivityVo("xplr")
    if acVo and activityVoApi:isStart(acVo) == true and acXplrVoApi then
        local lbY = 5
        local priIndex = 3
        local priUnlock = acXplrVoApi:checkPriUnlock(priIndex)
        if priUnlock == true then
            local priCfg = acXplrVoApi:getAcCfg("privilegeList")[priIndex]
            local descLb = G_addWrapLb(self.contentBg, ccp(G_getW(self.contentBg)/2, lbY), getlocal("ac_xplr_pri3Desc", {priCfg.value[1]*100}), G_getLS(20,16), G_getW(self.contentBg)-10, {anchorCcp=ccp(0.5,0), childNum=1, lbType="center"})
            descLb:setColor(ccc3(227, 130, 109))
            btnY = lbY + G_getH(descLb) + 35
        end
    end

    local getPropInfo = mechaVoApi:computeCardSaleGetNum() -- 分解可能获得的基础道具
    local itemNode = CCNode:create()
    itemNode:setAnchorPoint(ccp(0.5, 0.5))
    itemNode:setPosition(self.conW/2, btnY+45)
    local iconW = 40
    local nodeW = 0
    for k, v in pairs(getPropInfo) do
        self["getItemSp"..k] = G_addItem(itemNode, self.layerNum, ccp(nodeW, 0), iconW, v, {isNoBg=true,isShowNum=false,anchorCcp=ccp(0,0.5)})
        nodeW = nodeW + iconW
        self["getItemLb"..k] = G_addLb(itemNode, ccp(nodeW, 0), "x"..v.num, G_t5, {anchorCcp=ccp(0,0.5), childNum=3})
        nodeW = nodeW + G_getW(self["getItemLb"..k])
        if k ~= #getPropInfo then
            nodeW = nodeW + 10
        end
    end

    itemNode:setContentSize(CCSizeMake(nodeW, 1))
    self.contentBg:addChild(itemNode)

    local function refreshGetItemNode(tempProp)
        local nodeW = 0
        for k, v in pairs(tempProp) do
            self["getItemSp"..k]:setPositionX(nodeW)
            nodeW = nodeW + iconW
            -- 数量
            self["getItemLb"..k]:setPositionX(nodeW)
            self["getItemLb"..k]:setString("x"..v.num)
            nodeW = nodeW + G_getW(self["getItemLb"..k])
            if k ~= #getPropInfo then
                nodeW = nodeW + 10
            end
        end
        itemNode:setContentSize(CCSizeMake(nodeW, 1))
    end

    -- local propItem = FormatItem(mechaVoApi:getCfg("chipTrans"),nil,true)[1]
    -- local getItemSp = G_addItem(self.contentBg, self.layerNum, ccp(self.conW/2-10,btnY+45), 40, propItem, {isNoBg=true,isShowNum=false,anchorCcp=ccp(1,0.5)})
    -- local getItemNum = 0
    -- local getItemNumLb = G_addLb(self.contentBg, ccp(G_getPx(getItemSp)+5,G_getPy(getItemSp)), "x"..getItemNum, G_t5, {anchorCcp=ccp(0,0.5), childNum=3})
    local selectList = {}
    local checkSpTb = {}
    
    self.cardList = mechaVoApi:getPlanCanEquipCardsWithFilter(nil,nil,self.attIndexList,self.filterColorList,mechaVoApi:getAllCard(true))
    local function getCidList()
        local clist = {}
        for k,v in pairs(selectList) do
            if v == true then
                local idx = tonumber(k)
                if self.cardList[idx] then
                    table.insert(clist, self.cardList[idx].id)
                end
            end
        end
        return clist
    end

    local getItemInfo = getPropInfo
    local function refreshGetNum()
        getItemInfo = mechaVoApi:computeCardSaleGetNum(getCidList())
        refreshGetItemNode(getItemInfo)
    end

    local function selectCardHandler(index)
        local checkSp = checkSpTb[index]
        if G_isNull(checkSp) == false then
            if checkSp:isVisible() == false then
                selectList[tostring(index)] = true
            else
                selectList[tostring(index)] = nil
            end
            checkSp:setVisible(not checkSp:isVisible())
        end
    end

    local allCheckSp = nil
    local function clickAllHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if G_isNull(allCheckSp) == false then
            for k,v in pairs(checkSpTb) do
                if G_isNull(v) == false then
                    if allCheckSp:isVisible() == false then
                        selectList[tostring(k)] = true
                    else
                        selectList[tostring(k)] = nil
                    end
                    v:setVisible(not allCheckSp:isVisible())
                end
            end
            allCheckSp:setVisible(not allCheckSp:isVisible())
            refreshGetNum()
        end
    end
    local checkBgSp = G_addSp(self.contentBg, ccp(self.conW-120, btnY), "newUI_select2.png", {noTouch=true,anchorCcp=ccp(0.5,0.5), childNum=2})
    allCheckSp = G_addSp(self.contentBg, ccp(G_getPx(checkBgSp), G_getPy(checkBgSp)), "newUI_select1.png", {callFun=clickAllHandler, layerNum=self.layerNum, touchNum=6, anchorCcp=ccp(0.5,0.5), childNum=3})
    allCheckSp:setVisible(false)

    G_addWrapLb(self.contentBg, ccp(G_getPx(allCheckSp)+G_getW(allCheckSp)/2+3,G_getPy(allCheckSp)), getlocal("selectAll"), G_getLS(20,16), self.conW-(G_getPx(allCheckSp)+G_getW(allCheckSp)/2)-10, {anchorCcp=ccp(0,0.5), childNum=3, lbType="center", lbTypeV="center", isBold=true})

    local tvWidth = self.conW-12
    local cellHeight = 110
    local iconHeight = cellHeight-20
    local oneRowNum = 4
    local cellNum = math.ceil(SizeOfTable(self.cardList)/oneRowNum)
    local listTv = nil
    local posXTb = G_getIconSequencePosx(2,tvWidth/oneRowNum,tvWidth/2,oneRowNum)
    
    -- 显示部队列表
    local function showTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(tvWidth, cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            for k = 1, oneRowNum, 1 do
                local index = idx*oneRowNum + k
                local cellData = self.cardList[index]
                if cellData then

                    local function checkTvScroll()
                        if listTv and listTv:getScrollEnable()==true and listTv:getIsScrolled()==false then
                            return true
                        else
                            return false
                        end
                    end

                    local iconSp = mechaVoApi:getCardSp(cellData.id, checkTvScroll, self.layerNum+1, self)
                    iconSp:setPosition(posXTb[k],cellHeight/2)
                    iconSp:setTouchPriority(-(self.layerNum-1)*20-3)
                    iconSp:setScale(iconHeight/G_getH(iconSp))
                    cell:addChild(iconSp,2)

                    local cellBgSp = G_addSp(cell, ccp(posXTb[k],cellHeight/2), "mecha_cardCellBg.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})

                    local function clickCheckHandler()
                        if G_checkClickEnable()==false then
                            do return end
                        else
                            base.setWaitTime=G_getCurDeviceMillTime()
                        end
                        if checkTvScroll() == false then
                            do return end
                        end
                        PlayEffect(audioCfg.mouseClick)
                        selectCardHandler(index)
                        refreshGetNum()
                    end

                    local bgSp = G_addSp(cell, ccp(G_getPx(cellBgSp)+G_getW(cellBgSp)/2, G_getPy(cellBgSp)-G_getH(cellBgSp)/2), "newUI_checkBg_2.png", {callFun=clickCheckHandler,layerNum=self.layerNum, touchNum=3,anchorCcp=ccp(1,0), childNum=5})

                    local sp = G_addSp(cell, ccp(G_getPx(bgSp)-G_getW(bgSp)/2, G_getPy(bgSp)+G_getH(bgSp)/2), "newUI_checkFlag_2.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=6})
                    sp:setVisible(false)
                    checkSpTb[index] = sp
                end
            end

            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded" then
        end
    end

    local hd=LuaEventHandler:createHandler(showTvCallBack)
    listTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(tvWidth,self.conH-140),nil)
    listTv:setPosition(6,btnY+65)
    listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    listTv:setMaxDisToBottomOrTop(50)
    self.contentBg:addChild(listTv,3)

    -- G_addScale9Sp(self.contentBg, ccp(6,120), "newUI_bkg9.png", CCRect(9, 9, 2, 2), CCSizeMake(tvWidth, self.conH-130), {anchorCcp=ccp(0,0), childNum=2,})

    self.addTableViewForbidSp = true -- 增加屏蔽层
    self.tvForbidCfg = { {G_getPy(self.contentBg)-5, G_getPy(self.contentBg)-G_getH(self.contentBg)+125}, 5}

    local function clickHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local clist = getCidList()
        if SizeOfTable(clist) <= 0 then
            G_showTipsDialog(getlocal("pleaseChooseStr"))
            do return end
        end
        local function requestCallBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                G_showTipsDialog(getlocal("alliance_successfulOperation"))

                if sData.data.reward then
                    FormatItem2(sData.data.reward,nil,true)
                end

                local cb = self.operateCallBack
                if cb then
                    cb()
                end
                self:close()
            end
        end
        local function confirm()
            socketHelper:mechaCardSale(requestCallBack,clist)
        end
        local tipStr = ""
        local cf1Info = {}
        local cf2Info = {}
        for k, v in pairs(getItemInfo) do
            if v.key == "cf1" then
                cf1Info = {v.name, v.num}
            elseif v.key == "cf2" then
                cf2Info = {v.name, v.num}
            end
        end
        if cf2Info[2] and cf2Info[2] > 0 then
            tipStr = getlocal("mecha_cpu_prompt10", {SizeOfTable(clist), cf2Info[1], cf2Info[2], cf1Info[1], cf1Info[2]})
        else
            tipStr = getlocal("mecha_cpu_prompt4",{SizeOfTable(clist), cf1Info[2]})
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),tipStr,nil,self.layerNum+1)
    end
    local okItem , btnMenu = G_addBtn(self.contentBg, self.layerNum, ccp(0,0), getlocal("confirm"), "newUI_btn4.png","newUI_btn4.png", clickHandler, {touchNum=6, anchorCcp=ccp(0.5,0.5)})
    okItem:setPosition(self.conW*0.5, btnY)

    local function onClickFilter(tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local function refreshCardTv()
            if self:checkCanRefresh()==false then
                do return end
            end
            self.cardList = mechaVoApi:getPlanCanEquipCardsWithFilter(nil,nil,self.attIndexList,self.filterColorList,mechaVoApi:getAllCard(true))
            cellNum = math.ceil(SizeOfTable(self.cardList)/oneRowNum)
            listTv:reloadData()
        end

        if tag == 101 then 
            local function operateCallBack(attIndexTb)
                self.attIndexList = attIndexTb
                refreshCardTv()
            end
            -- 按属性筛选
            mechaVoApi:showCardFilterSelectSD(self.layerNum+1,self,1,operateCallBack,self.attIndexList)
        else
            local function operateCallBack(colorTb)
                self.filterColorList = colorTb
                refreshCardTv()
            end
            -- 按品质筛选
            mechaVoApi:showCardFilterSelectSD(self.layerNum+1,self,2,operateCallBack,self.filterColorList)
        end
    end

    local sortAttItem = GetButtonItem6("newUI_filter_number.png", onClickFilter)
    sortAttItem:setAnchorPoint(ccp(0,0.5))
    sortAttItem:setPosition(20,G_getPy(okItem))
    btnMenu:addChild(sortAttItem)
    sortAttItem:setTag(101)

    local sortColorItem = GetButtonItem6("newUI_filter_color.png", onClickFilter)
    sortColorItem:setAnchorPoint(ccp(0,0.5))
    sortColorItem:setPosition(G_getPx(sortAttItem)+G_getW(sortAttItem)+20,G_getPy(okItem))
    btnMenu:addChild(sortColorItem)
    sortColorItem:setTag(102)
end








