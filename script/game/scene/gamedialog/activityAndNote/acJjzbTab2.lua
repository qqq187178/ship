-- 商店
acJjzbTab2=commonDialog:new()

function acJjzbTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acJjzbTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acJjzbTab2:sortShopList()
    local tempTb = {}
    self.shopList = {}

    for k, v in pairs(acJjzbVoApi:getAcCfg("exchangeList")) do
        if G_getCache("acJjzb_itemNumber_"..v.index) == "1" then
            table.insert(self.shopList,v)
        else
            table.insert(tempTb,v)
        end
    end

    for k, v in pairs(tempTb) do
        table.insert(self.shopList,v)
    end

end

function acJjzbTab2:initTableView()
    -- banner
    self.banner = G_addSp(self.bgLayer, ccp(G_SW/2, G_SH-80), "ac_jjzb_banner.jpg", {noTouch=true, anchorCcp=ccp(0.5, 1), childNum=0, noTouch=true})

    local sy=G_SH-178
    local fontSize = G_getLS(20, 18)

    -- 活动时间
    local timeStr1 = acJjzbVoApi:getTimeStr()
    local timeLabel1 = G_addLb(self.bgLayer, ccp(G_SW/2, sy), getlocal("activity_timeLabel")..":", fontSize, {anchorCcp=ccp(0.5, 0),childNum=12,fColor=G_subTitleColor})
    local timeLabel11 = G_addLb(self.bgLayer, ccp(G_SW/2, sy), timeStr1, fontSize, {anchorCcp=ccp(0.5, 1),childNum=12})
    -- i
    local cfg = acJjzbVoApi:getAcCfg()
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-20, G_SH-180), 7, "ac_jjzb_info", {touchNum=6,anchorCcp=ccp(1, 0.5), paramTb={{}, {}}, childNum=12})

    self:sortShopList()
    
    local len=#acJjzbVoApi:getAcCfg("exchangeList")
    local cellH=160
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,15), self.layerNum, CCSizeMake(G_SW, G_SH-15-380), callFun, callFun2, cellH, len, {childNum=3})

    self:refreshShowCoin()
end

function acJjzbTab2:tvHandler(cell,idx,cellH)
    local acCfg = acJjzbVoApi:getAcCfg()
    local vo = acJjzbVoApi:getAcVo()
    local curItemCfg = self.shopList[idx+1]
    local coin1Num = bagVoApi:getItemNumId(FormatItem(acCfg.specialProp,nil,true)[1].id)
    local coin2Num = bagVoApi:getItemNumId(FormatItem(acCfg.specialProp1,nil,true)[1].id)

    if curItemCfg.count == nil then
        curItemCfg.count = 999999
    end

    local backSprie=G_addSp(cell, ccp(G_SW/2,cellH/2), "ac_jjzb_itemBg.png", {anchorCcp=ccp(0.5,0.5)})

    --显示剩余次数
    local buyNum = acJjzbVoApi:getExchangeTimesById(curItemCfg.index)
    local timesLb

    if curItemCfg.count ~= 999999 then
        timesLb = G_addLb(backSprie, ccp(15, G_getH(backSprie)-5), getlocal("ac_activeShop_limitLb1",{(curItemCfg.count-buyNum),curItemCfg.count}), G_getLS(20,16), {anchorCcp=ccp(0,1)})
    else
        timesLb = G_addLb(backSprie, ccp(15, G_getH(backSprie)-5), getlocal("ac_activeShop_limitLb2"), G_getLS(20,16), {anchorCcp=ccp(0,1)})
    end

    if curItemCfg.count - buyNum == 0 then
        timesLb:setColor(ccc3(251,74,64))
    end
    --显示物品
    local rewardTb = FormatItem(curItemCfg.r,nil,true)
    local curX = 15
    local itemW = 70
    for k, v in pairs(rewardTb) do
        local item = G_addItem(backSprie, self.layerNum, ccp(curX,G_getH(backSprie)-38), itemW, v, {anchorCcp=ccp(0,1),isShowNum=true,showFdj=true})
        curX = curX + 10 + itemW
    end

    --提醒兑换
    local function clickCheckBox()
        if G_getCache("acJjzb_itemNumber_"..curItemCfg.index) == "1" then
            G_setCache("acJjzb_itemNumber_"..curItemCfg.index,0)
        else
            G_setCache("acJjzb_itemNumber_"..curItemCfg.index,1)
        end
        self.parent:update()
    end
    local btnImg = "ac_jjzb_check0.png"
    if G_getCache("acJjzb_itemNumber_"..curItemCfg.index) == "1" then
        btnImg = "ac_jjzb_check1.png"
    end
    local checkBox = G_addBtn(backSprie, self.layerNum, ccp(15,5), "", btnImg, btnImg, clickCheckBox, {anchorCcp=ccp(0,0),scale=0.9})
    G_addLb(backSprie, ccp(55, 20), getlocal("ac_hljf_lab2"), G_getLS(20,16), {anchorCcp=ccp(0,0.5)})

    local function buyFun()
        if (curItemCfg.num and coin1Num < curItemCfg.num) or (curItemCfg.num1 and coin2Num < curItemCfg.num1) then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("notenoughprop"),30)
            return
        end
        local function callback(num)
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.jjzb then
                    acJjzbVoApi:updateData(sData.data.jjzb) 
    
                    if sData.data.reward then
                        FormatItem2(sData.data.reward, nil, true)
                        local tb = FormatItem(sData.data.reward)
                        for m,n in pairs(tb) do
                            if n.type ~= "p" then
                                G_addPlayerAward(n.type,n.key,n.id,n.num,nil,true)
                            end
                        end  
                    end
                    -- if curItemCfg.num then
                    --     bagVoApi:useItemNumId(FormatItem(acCfg.specialProp,nil,true)[1].id,num*curItemCfg.num)
                    -- end
                    -- if curItemCfg.num1 then
                    --     bagVoApi:useItemNumId(FormatItem(acCfg.specialProp1,nil,true)[1].id,num*curItemCfg.num1)
                    -- end
                    self:updateUI()
                end
            end
            socketHelper:jjzb_exchange(curItemCfg.index,num,realSwitchSubTab)
        end
        local maxNum
        local shopProp
        local costItemNumTb
        local hasBuy = acJjzbVoApi:getExchangeTimesById(curItemCfg.index)
        local limitNum = curItemCfg.count-hasBuy

        if curItemCfg.limit == 999999 then
            limitNum = 999999
        end
        if curItemCfg.num and curItemCfg.num1 == nil then
            maxNum = math.min(math.floor(coin1Num/curItemCfg.num),limitNum)
            shopProp = {FormatItem(acCfg.specialProp,nil,true)[1]}
            costItemNumTb = {curItemCfg.num}
        elseif curItemCfg.num1 and curItemCfg.num == nil then
            maxNum = math.min(math.floor(coin2Num/curItemCfg.num1),limitNum)
            shopProp = {FormatItem(acCfg.specialProp1,nil,true)[1]}
            costItemNumTb = {curItemCfg.num1}
        elseif curItemCfg.num1 and curItemCfg.num then
            local temp = math.min(math.floor(coin1Num/curItemCfg.num),math.floor(coin2Num/curItemCfg.num1))
            maxNum = math.min(temp,limitNum)
            shopProp = FormatItem(acCfg.specialProp,nil,true)
            table.insert(shopProp, FormatItem(acCfg.specialProp1,nil,true)[1])
            costItemNumTb = {curItemCfg.num,curItemCfg.num1}
        end
        require "luascript/script/game/scene/gamedialog/activityAndNote/acRcxl3ExchangeSDialog"
        local sd=acRcxl3ExchangeSDialog:new()
        sd:init(self.layerNum+2,curItemCfg.r,shopProp,costItemNumTb,{callback=callback,maxNum=maxNum,btnLable="code_gift"})
    end
    local btnEnable = true
    local btnStr = getlocal("code_gift")
    if (curItemCfg.num and coin1Num < curItemCfg.num) or (curItemCfg.num1 and coin2Num < curItemCfg.num1) or (curItemCfg.count-buyNum < 1) then
        btnEnable = false
        btnStr = getlocal("code_gift")
    end

    G_addBtn(backSprie, self.layerNum, ccp(G_getW(backSprie)-10,10), btnStr, "newUI_btn6.png", "newUI_btn6.png", buyFun, {anchorCcp=ccp(1,0),enabled=btnEnable})

    if curItemCfg.num and curItemCfg.num1 == nil then
        local coin1NumLb = G_addLb(backSprie, ccp(G_getW(backSprie)-90,15+55), curItemCfg.num, 20, {anchorCcp=ccp(0,0)})

        G_addItem(coin1NumLb, self.layerNum-1, ccp(-5,10), 30, FormatItem(acCfg.specialProp,nil,true)[1], {anchorCcp=ccp(1,0.5),isNoBg=true})
    elseif curItemCfg.num1 and curItemCfg.num == nil then
        local coin2NumLb = G_addLb(backSprie, ccp(G_getW(backSprie)-90,15+55), curItemCfg.num1, 20, {anchorCcp=ccp(0,0)})

        G_addItem(coin2NumLb, self.layerNum-1, ccp(-5,10), 30, FormatItem(acCfg.specialProp1,nil,true)[1], {anchorCcp=ccp(1,0.5),isNoBg=true})
    elseif curItemCfg.num1 and curItemCfg.num then
        local coin1NumLb = G_addLb(backSprie, ccp(G_getW(backSprie)-90,15+55), curItemCfg.num, 20, {anchorCcp=ccp(0,0)})
        local coin2NumLb = G_addLb(backSprie, ccp(G_getW(backSprie)-90,45+55), curItemCfg.num1, 20, {anchorCcp=ccp(0,0)})

        G_addItem(coin1NumLb, self.layerNum-1, ccp(-5,10), 30, FormatItem(acCfg.specialProp,nil,true)[1], {anchorCcp=ccp(1,0.5),isNoBg=true})
        G_addItem(coin2NumLb, self.layerNum-1, ccp(-5,10), 30, FormatItem(acCfg.specialProp1,nil,true)[1], {anchorCcp=ccp(1,0.5),isNoBg=true})
    end
end


function acJjzbTab2:refreshShowCoin()
    if self.coinNode and G_isNull(self.coinNode) == false then
        self.coinNode:removeFromParentAndCleanup(true)
        self.coinNode = nil
    end
    local nodeW,nodeH = G_getW(self.banner), G_getH(self.banner)
    local coinNode = CCNode:create()
    coinNode:setAnchorPoint(ccp(0,0))
    coinNode:setPosition(ccp(0,0))
    coinNode:setContentSize(CCSizeMake(nodeW,nodeH))
    self.banner:addChild(coinNode, 2)

    local vo = acJjzbVoApi:getAcVo()
    local acCfg = acJjzbVoApi:getAcCfg()

    local showCoins = {FormatItem(acCfg.specialProp,nil,true)[1], FormatItem(acCfg.specialProp1,nil,true)[1]}

    local coin1Num = bagVoApi:getItemNumId(showCoins[1].id) or 0
    local coin2Num = bagVoApi:getItemNumId(showCoins[2].id) or 0

    local numbg1 = G_addSp(coinNode, ccp(G_getW(coinNode)-130,9), "ac_jjzb_numbg.png", {anchorCcp=ccp(0,0)})
    local numbg2 = G_addSp(coinNode, ccp(G_getW(coinNode)-130,44), "ac_jjzb_numbg.png", {anchorCcp=ccp(0,0)})
    numbg1:setScaleX(0.8)
    numbg2:setScaleX(0.8)
    local numberStr1, numberStr2 = coin1Num, coin2Num
    if coin1Num > 999999 then
        numberStr1 = FormatNumber(coin1Num)
    end
    if coin2Num > 999999 then
        numberStr2 = FormatNumber(coin2Num)
    end
    self.coin1NumLb = G_addLb(coinNode, ccp(G_getW(coinNode)-110,10), numberStr1, 20, {anchorCcp=ccp(0,0),childNum=9})
    self.coin2NumLb = G_addLb(coinNode, ccp(G_getW(coinNode)-110,45), numberStr2, 20, {anchorCcp=ccp(0,0),childNum=9})

    G_addItem(self.coin1NumLb, self.layerNum, ccp(-5,10), 30, showCoins[1], {anchorCcp=ccp(1,0.5),childNum=9,isNoBg=true, touchNum=8})
    G_addItem(self.coin2NumLb, self.layerNum, ccp(-5,10), 30, showCoins[2], {anchorCcp=ccp(1,0.5),childNum=9,isNoBg=true, touchNum=8})

    self.coinNode = coinNode
end

function acJjzbTab2:updateUI()
    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == false then
        return
    end

    local vo = acJjzbVoApi:getAcVo()
    if vo ~= nil then
        if activityVoApi:isStart(vo) == false then
            if self ~= nil then
                self:close()
            end
        elseif self ~= nil then
            if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == true then
                self:refreshShowCoin()
                self:sortShopList()
                if self.tv then
                    local recordPoint=self.tv:getRecordPoint()
                    self.tv:reloadData()
                    self.tv:recoverToRecordPoint(recordPoint)
                end
            end
        end
    end
end

function acJjzbTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
