acActiveShopTab1=commonDialog:new()

function acActiveShopTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acActiveShopTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acActiveShopTab1:sortShopList()
    local acCfg = acActiveShopVoApi:getCfg()
    local vo = acActiveShopVoApi:getAcVo()
    local tempTb = {}
    self.shopList = {}

    for k, v in pairs(acCfg.shopList[1]) do
        if G_getCache("acCND21_itemNumber_1"..v.index) == "1" then
            table.insert(self.shopList,v)
        else
            table.insert(tempTb,v)
        end
    end

    for k, v in pairs(tempTb) do
        table.insert(self.shopList,v)
    end

end

function acActiveShopTab1:initTableView()
    local acCfg = acActiveShopVoApi:getCfg()
    local vo = acActiveShopVoApi:getAcVo()

    self:sortShopList()
    
    self.cellH=160
    -- local len=#acCfg.shopList[1]
    -- local function callFun(cell,idx,cellH)
    --     self:tvHandler(cell,idx,cellH)
    -- end
    -- local function callFun2(isMoved)
    --     self.isMoved = isMoved
    -- end
    -- self.tv = G_addTv(self.bgLayer, ccp(0,0), self.layerNum, CCSizeMake(G_SW, G_SH-390), callFun, callFun2, cellH, len, {touchNum=5})

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW, G_SH-390),nil)
    tv:setAnchorPoint(ccp(0,0))
    tv:setPosition(ccp(0, 0))
    tv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(tv)
    self.tv=tv
end

function acActiveShopTab1:eventHandler(handler,fn,idx,cel)
    local acCfg = acActiveShopVoApi:getCfg()

    if fn=="numberOfCellsInTableView" then
        local len=#acCfg.shopList[1]
        return len
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(G_VisibleSizeWidth, self.cellH)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        if (idx <= 9) then
            self:initCell(cell,idx,self.cellH)
        else
            local function delayshow()
                self:initCell(cell,idx, self.cellH)
            end
            local dly=CCDelayTime:create((math.abs(10-idx))*0.1)
            local callFunc=CCCallFunc:create(delayshow)
            local seq=CCSequence:createWithTwoActions(dly,callFunc)
            cell:runAction(seq)
        end
        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end

function acActiveShopTab1:initCell(cell,idx)
    local acCfg = acActiveShopVoApi:getCfg()
    local vo = acActiveShopVoApi:getAcVo()
    local curItemCfg = self.shopList[idx+1]
    local coin1Num = bagVoApi:getItemNumId(FormatItem(acCfg.shopProp,nil,true)[1].id)
    local coin2Num = bagVoApi:getItemNumId(FormatItem(acCfg.shopProp,nil,true)[2].id)
    if curItemCfg.limit == nil then
        curItemCfg.limit = 999999
    end

    local cellBg = "acXR22_shopCellBg.png"
    if vo.acCfg.version == 7 then
        cellBg = "acXR22_shopCellBg2.png"
    elseif vo.acCfg.version == 9 then
        cellBg = "acJSZLG_shopCellBg.png"
    elseif vo.acCfg.version >= 10 then
        cellBg = "acShop_cellBg_v"..vo.acCfg.version..".png"
    end
    local backSprie=G_addSp(cell, ccp(G_SW/2,self.cellH/2), cellBg, {anchorCcp=ccp(0.5,0.5)})

    --显示剩余次数
    if curItemCfg.limit ~= 999999 then
        G_addLb(backSprie, ccp(15, G_getH(backSprie)-5), getlocal("ac_activeShop_limitLb1",{(curItemCfg.limit-vo.s1[curItemCfg.index]),curItemCfg.limit}), G_getLS(20,16), {anchorCcp=ccp(0,1)})
    else
        G_addLb(backSprie, ccp(15, G_getH(backSprie)-5), getlocal("ac_activeShop_limitLb2"), G_getLS(20,16), {anchorCcp=ccp(0,1)})
    end

    --显示物品
    local rewardTb = FormatItem(curItemCfg.r,nil,true)
    local curX = 15
    local itemW = 70
    for k, v in pairs(rewardTb) do
        local item = G_addItem(backSprie, self.layerNum, ccp(curX,G_getH(backSprie)-38), itemW, v, {anchorCcp=ccp(0,1),isShowNum=true,touchNum=3})
        if v.type=="p" then
            G_showPropDetail2(v.key,item,nil,nil,self.layerNum,nil,0,nil,-(self.layerNum-1)*20-4)--宝箱
        end
        curX = curX + 10 + itemW
    end

    --提醒兑换
    local function clickCheckBox()
        if G_getCache("acCND21_itemNumber_1"..curItemCfg.index) == "1" then
            G_setCache("acCND21_itemNumber_1"..curItemCfg.index,0)
        else
            G_setCache("acCND21_itemNumber_1"..curItemCfg.index,1)
        end
        self.parent:update()
    end
    local btnImg = "acCND21_check0.png"
    if G_getCache("acCND21_itemNumber_1"..curItemCfg.index) == "1" then
        btnImg = "acCND21_check1.png"
    end
    local checkBox = G_addBtn(backSprie, self.layerNum, ccp(15,5), "", btnImg, btnImg, clickCheckBox, {anchorCcp=ccp(0,0),scale=0.9})
    G_addLb(backSprie, ccp(55, 20), getlocal("ac_hljf_lab2"), G_getLS(20,16), {anchorCcp=ccp(0,0.5)})

    local function buyFun()
        if (curItemCfg.value1 and coin1Num < curItemCfg.value1) or (curItemCfg.value2 and coin2Num < curItemCfg.value2) then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("notenoughprop"),30)
            return
        end
        local function callback(num)
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.activeShop then
                    acActiveShopVoApi:updateData(sData.data.activeShop) 
    
                    if sData.data.activeShop.rewards then
                        FormatItem2(sData.data.activeShop.rewards, true, true)
                    end
                    if curItemCfg.value1 then
                        bagVoApi:useItemNumId(FormatItem(acCfg.shopProp,nil,true)[1].id,num*curItemCfg.value1)
                    end
                    if curItemCfg.value2 then
                        bagVoApi:useItemNumId(FormatItem(acCfg.shopProp,nil,true)[2].id,num*curItemCfg.value2)
                    end
                    self.parent:update()
                    if sData.data.dormitory then
                        dormitoryVoApi:onRefreshData(sData.data.dormitory)
                    end
                    -- G_dadian2("ac_rcxl3_shop_"..(idx+1),num) bagVoApi:useItemNumId(1234,num)
                end
            end
            socketHelper:activeShop_shop(1,curItemCfg.index,num,realSwitchSubTab)
        end
        local maxNum
        local shopProp
        local costItemNumTb
        local limitNum = curItemCfg.limit-vo.s1[curItemCfg.index]
        if curItemCfg.limit == 999999 then
            limitNum = 999999
        end
        local propTb = FormatItem(acCfg.shopProp,nil,true)
        if curItemCfg.value1 and curItemCfg.value2 == nil then
            maxNum = math.min(math.floor(coin1Num/curItemCfg.value1),limitNum)
            shopProp = {propTb[1]}
            costItemNumTb = {curItemCfg.value1}
        elseif curItemCfg.value2 and curItemCfg.value1 == nil then
            maxNum = math.min(math.floor(coin2Num/curItemCfg.value2),limitNum)
            shopProp = {propTb[2]}
            costItemNumTb = {curItemCfg.value2}
        elseif curItemCfg.value2 and curItemCfg.value1 then
            local temp = math.min(math.floor(coin1Num/curItemCfg.value1),math.floor(coin2Num/curItemCfg.value2))
            maxNum = math.min(temp,limitNum)
            shopProp = {propTb[1], propTb[2]}
            costItemNumTb = {curItemCfg.value1,curItemCfg.value2}
        end
        
        G_showPropExchangeSD(self.layerNum+2,curItemCfg.r,shopProp,costItemNumTb,{callback=callback,maxNum=maxNum,btnLable="code_gift",isChristmas=(vo.version==7 or vo.version==8)})
    end
    local btnEnable = true
    local btnStr = getlocal("code_gift")
    if (curItemCfg.value1 and coin1Num < curItemCfg.value1) or (curItemCfg.value2 and coin2Num < curItemCfg.value2) or (curItemCfg.limit-vo.s1[curItemCfg.index] < 1) then
        btnEnable = false
        btnStr = getlocal("code_gift")
    end

    G_addBtn(backSprie, self.layerNum, ccp(G_getW(backSprie)-10,10), btnStr, "newUI_btn3.png", "newUI_btn3.png", buyFun, {anchorCcp=ccp(1,0),enabled=btnEnable, touchNum=4})

    if curItemCfg.value1 and curItemCfg.value2 == nil then
        local coin1NumLb = G_addLb(backSprie, ccp(G_getW(backSprie)-90,15+55), curItemCfg.value1, 20, {anchorCcp=ccp(0,0)})

        G_addItem(coin1NumLb, self.layerNum, ccp(-5,10), 30, FormatItem(acCfg.shopProp,nil,true)[1], {anchorCcp=ccp(1,0.5),isNoBg=true, touchNum=3})
    elseif curItemCfg.value2 and curItemCfg.value1 == nil then
        local coin2NumLb = G_addLb(backSprie, ccp(G_getW(backSprie)-90,15+55), curItemCfg.value2, 20, {anchorCcp=ccp(0,0)})

        G_addItem(coin2NumLb, self.layerNum, ccp(-5,10), 30, FormatItem(acCfg.shopProp,nil,true)[2], {anchorCcp=ccp(1,0.5),isNoBg=true, touchNum=3})
    elseif curItemCfg.value2 and curItemCfg.value1 then
        local coin1NumLb = G_addLb(backSprie, ccp(G_getW(backSprie)-90,15+55), curItemCfg.value1, 20, {anchorCcp=ccp(0,0)})
        local coin2NumLb = G_addLb(backSprie, ccp(G_getW(backSprie)-90,45+55), curItemCfg.value2, 20, {anchorCcp=ccp(0,0)})

        G_addItem(coin1NumLb, self.layerNum, ccp(-5,10), 30, FormatItem(acCfg.shopProp,nil,true)[1], {anchorCcp=ccp(1,0.5),isNoBg=true, touchNum=3})
        G_addItem(coin2NumLb, self.layerNum, ccp(-5,10), 30, FormatItem(acCfg.shopProp,nil,true)[2], {anchorCcp=ccp(1,0.5),isNoBg=true, touchNum=3})
    end

end

function acActiveShopTab1:updateUI()
    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == false then
        return
    end

    local vo = acActiveShopVoApi:getAcVo()
    if vo ~= nil then
        if activityVoApi:isStart(vo) == false then
            if self ~= nil then
                self:close()
            end
        elseif self ~= nil then
            if acActiveShopTab1:checkCanRefresh() == true then
                --在此刷新
                self:sortShopList()
                local recordPoint=self.tv:getRecordPoint()
                self.tv:reloadData()
                self.tv:recoverToRecordPoint(recordPoint)
            end
        end
    end
end

function acActiveShopTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
