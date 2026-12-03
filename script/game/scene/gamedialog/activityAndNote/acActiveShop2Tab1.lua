acActiveShop2Tab1=commonDialog:new()

function acActiveShop2Tab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acActiveShop2Tab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acActiveShop2Tab1:sortShopList()
    local acCfg = acActiveShop2VoApi:getCfg()
    local vo = acActiveShop2VoApi:getAcVo()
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

function acActiveShop2Tab1:initTableView()
    local acCfg = acActiveShop2VoApi:getCfg()
    local vo = acActiveShop2VoApi:getAcVo()

    self:sortShopList()
    
    local len=#acCfg.shopList[1]
    local cellH=160
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,0), self.layerNum, CCSizeMake(G_SW, G_SH-380), callFun, callFun2, cellH, len)
end

function acActiveShop2Tab1:tvHandler(cell,idx,cellH)
    local acCfg = acActiveShop2VoApi:getCfg()
    local vo = acActiveShop2VoApi:getAcVo()
    local curItemCfg = self.shopList[idx+1]
    local coin1Num = bagVoApi:getItemNumId(FormatItem(acCfg.shopProp,nil,true)[1].id)
    local coin2Num = bagVoApi:getItemNumId(FormatItem(acCfg.shopProp,nil,true)[2].id)
    if curItemCfg.limit == nil then
        curItemCfg.limit = 999999
    end

    local cellBg = "activeShop2_cellBg1.png"
    -- if vo.version == 7 then
    --     cellBg = "acXR22_shopCellBg2.png"
    -- elseif vo.version == 9 then
    --     cellBg = "acJSZLG_shopCellBg.png"
    -- elseif vo.version >= 10 then
    --     cellBg = "acShop_cellBg_v"..vo.version..".png"
    -- end
    local backSprie=G_addSp(cell, ccp(G_SW/2,cellH/2), cellBg, {anchorCcp=ccp(0.5,0.5)})

    --显示剩余次数
    if curItemCfg.limit ~= 999999 then
        local timesLb = G_addLb(backSprie, ccp(15, G_getH(backSprie)-5), getlocal("ac_activeShop_limitLb1",{(curItemCfg.limit-vo.s1[curItemCfg.index]),curItemCfg.limit}), G_getLS(20,16), {anchorCcp=ccp(0,1)})
        if curItemCfg.limit - vo.s1[curItemCfg.index] == 0 then
            timesLb:setColor(ccc3(155,52,60))
        end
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
    local btnImg = "activeShop2_selected.png"
    if G_getCache("acCND21_itemNumber_1"..curItemCfg.index) == "1" then
        btnImg = "activeShop2_selected1.png"
    end
    local checkBox = G_addBtn(backSprie, self.layerNum, ccp(15,5), "", btnImg, btnImg, clickCheckBox, {anchorCcp=ccp(0,0),scale=0.9})
    G_addLb(backSprie, ccp(55, 20), getlocal("ac_hljf_lab2"), G_getLS(20,16), {anchorCcp=ccp(0,0.5)})

    local function buyFun()
        if (curItemCfg.value1 and coin1Num < curItemCfg.value1) or (curItemCfg.value2 and coin2Num < curItemCfg.value2) then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("notenoughprop"),30)
            return
        end

        local openday = acCfg.openDate[1]
        local needSecond = openday*24*60*60
        local curSecond = base.serverTime - vo.st
        local lastSecond = needSecond - curSecond
        if lastSecond > 0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("not_open"),30)
            return
        end

        local function callback(num)
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.activeShop2 then
                    acActiveShop2VoApi:updateData(sData.data.activeShop2) 
    
                    if sData.data.activeShop2.rewards then
                        G_dayin(sData.data.activeShop2.rewards)
                        FormatItem2(sData.data.activeShop2.rewards, true, true)
                    end
                    if curItemCfg.value1 then
                        bagVoApi:useItemNumId(FormatItem(acCfg.shopProp,nil,true)[1].id,num*curItemCfg.value1)
                    end
                    if curItemCfg.value2 then
                        bagVoApi:useItemNumId(FormatItem(acCfg.shopProp,nil,true)[2].id,num*curItemCfg.value2)
                    end
                    self.parent:update()
                    -- G_dadian2("ac_rcxl3_shop_"..(idx+1),num) bagVoApi:useItemNumId(1234,num)
                end
            end
            socketHelper:activeShop2_shop(1,curItemCfg.index,num,realSwitchSubTab)
        end
        local maxNum
        local shopProp
        local costItemNumTb
        local limitNum = curItemCfg.limit-vo.s1[curItemCfg.index]
        if curItemCfg.limit == 999999 then
            limitNum = 999999
        end
        if curItemCfg.value1 and curItemCfg.value2 == nil then
            maxNum = math.min(math.floor(coin1Num/curItemCfg.value1),limitNum)
            shopProp = {FormatItem(acCfg.shopProp,nil,true)[1]}
            costItemNumTb = {curItemCfg.value1}
        elseif curItemCfg.value2 and curItemCfg.value1 == nil then
            maxNum = math.min(math.floor(coin2Num/curItemCfg.value2),limitNum)
            shopProp = {FormatItem(acCfg.shopProp,nil,true)[2]}
            costItemNumTb = {curItemCfg.value2}
        elseif curItemCfg.value2 and curItemCfg.value1 then
            local temp = math.min(math.floor(coin1Num/curItemCfg.value1),math.floor(coin2Num/curItemCfg.value2))
            maxNum = math.min(temp,limitNum)
            shopProp = FormatItem(acCfg.shopProp,nil,true)
            costItemNumTb = {curItemCfg.value1,curItemCfg.value2}
        end
        require "luascript/script/game/scene/gamedialog/activityAndNote/acRcxl3ExchangeSDialog"
        local sd=acRcxl3ExchangeSDialog:new()
        sd:init(self.layerNum+2,curItemCfg.r,shopProp,costItemNumTb,{callback=callback,maxNum=maxNum,btnLable="code_gift"})
    end
    local btnEnable = true
    local btnStr = getlocal("code_gift")
    if (curItemCfg.value1 and coin1Num < curItemCfg.value1) or (curItemCfg.value2 and coin2Num < curItemCfg.value2) or (curItemCfg.limit-vo.s1[curItemCfg.index] < 1) then
        btnEnable = false
        btnStr = getlocal("code_gift")
    end

    G_addBtn(backSprie, self.layerNum, ccp(G_getW(backSprie)-10,10), btnStr, "newUI_btn6.png", "newUI_btn6.png", buyFun, {anchorCcp=ccp(1,0),enabled=btnEnable})

    if curItemCfg.value1 and curItemCfg.value2 == nil then
        local coin1NumLb = G_addLb(backSprie, ccp(G_getW(backSprie)-90,15+55), curItemCfg.value1, 20, {anchorCcp=ccp(0,0)})

        G_addItem(coin1NumLb, self.layerNum-1, ccp(-5,10), 30, FormatItem(acCfg.shopProp,nil,true)[1], {anchorCcp=ccp(1,0.5),isNoBg=true})
    elseif curItemCfg.value2 and curItemCfg.value1 == nil then
        local coin2NumLb = G_addLb(backSprie, ccp(G_getW(backSprie)-90,15+55), curItemCfg.value2, 20, {anchorCcp=ccp(0,0)})

        G_addItem(coin2NumLb, self.layerNum-1, ccp(-5,10), 30, FormatItem(acCfg.shopProp,nil,true)[2], {anchorCcp=ccp(1,0.5),isNoBg=true})
    elseif curItemCfg.value2 and curItemCfg.value1 then
        local coin1NumLb = G_addLb(backSprie, ccp(G_getW(backSprie)-90,15+55), curItemCfg.value1, 20, {anchorCcp=ccp(0,0)})
        local coin2NumLb = G_addLb(backSprie, ccp(G_getW(backSprie)-90,45+55), curItemCfg.value2, 20, {anchorCcp=ccp(0,0)})

        G_addItem(coin1NumLb, self.layerNum-1, ccp(-5,10), 30, FormatItem(acCfg.shopProp,nil,true)[1], {anchorCcp=ccp(1,0.5),isNoBg=true})
        G_addItem(coin2NumLb, self.layerNum-1, ccp(-5,10), 30, FormatItem(acCfg.shopProp,nil,true)[2], {anchorCcp=ccp(1,0.5),isNoBg=true})
    end
end

function acActiveShop2Tab1:updateUI()
    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == false then
        return
    end

    local vo = acActiveShop2VoApi:getAcVo()
    if vo ~= nil then
        if activityVoApi:isStart(vo) == false then
            if self ~= nil then
                self:close()
            end
        elseif self ~= nil then
            if acActiveShop2Tab1:checkCanRefresh() == true then
                --在此刷新
                self:sortShopList()
                local recordPoint=self.tv:getRecordPoint()
                self.tv:reloadData()
                self.tv:recoverToRecordPoint(recordPoint)
            end
        end
    end
end

function acActiveShop2Tab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
