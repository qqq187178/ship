-- 沙滩小店 市集界面
acStxdTab1=commonDialog:new()

function acStxdTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    G_ap("public/acXzzz/acXzzzEff")
    G_ap("public/acCskf/acCskfImages")

    return nc
end

function acStxdTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self.myCode = acStxdVoApi:getSelfCode() -- 自己的分享码
    self.curShopCode = acStxdVoApi:getCurZHPCode() -- 当前商店对应的分享码
    self.shopInfo = nil -- 当前需要展示的商店信息
    self.refreshWt = acStxdVoApi:getWT() -- 当天的刷新时间
    local acAppear = acStxdVoApi:getAppear()

    -- 背景
    G_addSp_noPlist(self.bgLayer, "public/acStxd/acStxdV"..acAppear.."_bkg1.jpg", ccp(G_SW/2,G_SH-80), {anchorCcp=ccp(0.5, 1), childNum=3})


    -- 活动时间
    local fontSize = G_getLS(20, 16)
    local timeStr1, timeStr2 = acStxdVoApi:getTimeStr()
    local timeLabel1 = G_addLb(self.bgLayer, ccp(G_SW/2, G_SH-185), getlocal("activity_timeLabel")..": "..timeStr1, fontSize, {anchorCcp=ccp(0.5, 0.5), childNum=4})
    local timeLabel2 = G_addLb(self.bgLayer, ccp(G_SW/2, G_getPy(timeLabel1)-G_getH(timeLabel1)-3), getlocal("recRewardTime")..": "..timeStr2, fontSize, {anchorCcp=ccp(0.5, 0.5), childNum=4})

    self:initTableView()

    local function uiListener(event,data)
        if G_checkCanRrefreshAfterRequest(self, {layerType="CCLayer"})  == true then
            local l1, l2 = acStxdVoApi:getIncomeLog()
            self.log = l1
            self.log2 = l2
            if self.btnReward and (#l1> 0 or #l2 > 0) then
                self.btnReward:setVisible(true)  
            end
        end
    end
    self.uiListener=uiListener
    eventDispatcher:addEventListener("stxd.logRefresh",uiListener)

    return self.bgLayer
end

function acStxdTab1:initTableView()
    self:reqShopData(self.curShopCode)
end

-- 根据分享码拉取杂货铺数据
function acStxdTab1:reqShopData(code, callBack)
    -- 判断这个分享码是不是过期的
    local reqCode = code
    if code and code ~= self.myCode then
        local lastShopRT = acStxdVoApi:getLastShopRTime()
        if lastShopRT and G_getWeeTs(base.serverTime) ~= lastShopRT then
            reqCode = self.myCode
        end
    end

    local function callFunc(rData)
        if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == true then
            if next(rData) == nil or rData.price == nil then
                G_showTipsDialog(getlocal("ac_zhp_lb_codeInvalid"))
            else
                self.shopInfo = rData
                self:refreshItemNode()
                acStxdVoApi:setCurZHPCode(reqCode)
                self.curShopCode = acStxdVoApi:getCurZHPCode()
                self:addSellContent()
    
                if callBack then
                    callBack()
                end
            end
        end
    end
    if reqCode == self.myCode then
        acStxdVoApi:getZhpInfo(nil, callFunc)
    else
        acStxdVoApi:getZhpInfo(reqCode, callFunc)
    end
end

-- 出售的部分
function acStxdTab1:addSellContent()
    if self.sellBg and G_isNull(self.sellBg) == false then
        self.sellBg:removeFromParentAndCleanup(true)
        self.sellBg = nil
    end

    local acAppear = acStxdVoApi:getAppear()
    local sellBg = G_addSp_noPlist(self.bgLayer, "public/acStxd/acStxdV"..acAppear.."_bkg1.jpg", ccp(G_SW/2,G_SH-80), {anchorCcp=ccp(0.5, 1), childNum=3})
    sellBg:setOpacity(0)
    self.sellBg = sellBg
    local bgH = G_getH(self.sellBg)
    local isSelfShop = (self.myCode == self.curShopCode) -- 当前是不是自己的杂货铺
    local sellPropInfo = acStxdVoApi:getSellPropInfo() -- 可以出售的道具信息
    local shopPropInfo = acStxdVoApi:getShopPropInfo() -- 商店代币
    local sellLimit = acStxdVoApi:getAcCfg("sellLimit")
    local curSellNum = self.shopInfo.selln or 0 -- 当前杂货铺已经收购的数量
    local ownerName = self.shopInfo.nickname
    local sellBtnY = bgH-800

    local titleStr = ""
    if isSelfShop == true then
        titleStr = getlocal("ac_stxdV"..acAppear.."_shopTitleSelf")
        -- 收入记录
        local redSp
        local function btnHandler(tag,object)
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            if tag == 1 then
                -- local function callBack()
                --     redSp:setOpacity(0)
                --     self:refreshItemNode()
                -- end
                -- acStxdVoApi:showRecordSD(self.layerNum+1, callBack)
                local selfLog = acStxdVoApi:getSelfLog()
                local otherLog = self.shopInfo.taxlog

                acStxdVoApi:showRecordSD(self.layerNum+1, selfLog, otherLog)
            elseif tag == 2 then
                if acStxdVoApi:isRewardTime(true) == true then
                    do return end
                end
                acStxdVoApi:showShareSD(self.layerNum+1)
            end
        end
        local logBtn = G_addBtn(sellBg,self.layerNum,ccp(G_SW-40,sellBtnY),"","adj_icon_record.png","adj_icon_record.png",btnHandler,{anchorCcp=ccp(0.5, 0.5), tag=1})
        redSp = G_addSp(logBtn, ccp(G_getW(logBtn)-5, G_getH(logBtn)-5), "newNumBg.png", {anchorCcp=ccp(1, 1), opacity=0})
        
        -- 分享按钮
        local shareBtn = G_addBtn(sellBg,self.layerNum,ccp(G_getW(sellBg)-85,bgH-105),"","adj_icon_share.png","adj_icon_share.png",btnHandler,{anchorCcp=ccp(0.5, 0.5), tag=2, scale=0.8, lbTag=101})
        -- local btnLb3 = tolua.cast(shareBtn:getChildByTag(101),"CCLabelTTF")
        -- if btnLb3 then
        --     btnLb3:setAnchorPoint(ccp(0.5, 0))
        --     btnLb3:setPosition(ccp(G_getW(shareBtn)/2+15, 4))
        -- end
    else
        titleStr = getlocal("ac_stxdV"..acAppear.."_shopTitleOther", {ownerName})
        -- 返回按钮（回到自己的杂货铺）
        local function retHandler()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            self:reqShopData()
        end
        local retBtn = G_addBtn(sellBg,self.layerNum,ccp(G_getW(sellBg)-85,bgH-105),"","ac_zhpV2_btnRet.png","ac_zhpV2_btnRet.png",retHandler,{anchorCcp=ccp(0.5, 0.5), scale=0.8})
    end
    -- 杂货铺标题
    local titleLb = G_addLb(sellBg, ccp(G_getW(self.sellBg)/2, bgH - 180), titleStr, G_getLS(22,18), {anchorCcp=ccp(0.5, 0.5), fColor=G_ColorWhite})
    if acAppear == 3 or acAppear ==  4 then
        titleLb:setPositionX(140)
        titleLb:setPositionY(bgH - 164)
        if acAppear ==  4 then
            titleLb:setPositionY(bgH - 174)
        end
    end

    -- 按钮响应事件
    local function btnClick(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if tag == 3 then -- 商店
            local function buyCallBack()
                self:refreshItemNode()
            end
            acStxdVoApi:showShopSD(self.layerNum+1, buyCallBack)
        elseif tag == 4 then -- 串门
            if acStxdVoApi:isRewardTime(true) == true then
                do return end
            end
            local function inputCallBack(code)
                if code and code ~= "" then
                    self:reqShopData(code)
                end
            end
            acStxdVoApi:showVisitSD(self.layerNum+1, inputCallBack)
        elseif tag == 5 then -- 选出售数量
            if acStxdVoApi:isRewardTime(true) == true then
                do return end
            end
            local ownNum = acStxdVoApi:getAcItemNum(sellPropInfo.key)
            local canSellNum = sellLimit-curSellNum
            local canSellMaxNum = ownNum
            if isSelfShop == false then
                canSellMaxNum = math.min(sellLimit-curSellNum, ownNum)
            end
            -- 自己没有零件
            if ownNum <= 0 then -- 自己没有道具了
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_gpsj_lb8", {sellPropInfo.name}),30)
                do return end
            end

            local function selectCallback(selectNum)
                if selectNum and selectNum > 0 then
                    local function reqCallFunc()
                        self:reqShopData(self.curShopCode)

                        local r = {}
                        r[shopPropInfo.type] = {}
                        r[shopPropInfo.type][shopPropInfo.key] = self.shopInfo.price*selectNum
                        FormatItem2(r, nil, true)
                    end
                    acStxdVoApi:sellProp(selectNum, self.shopInfo.price, self.curShopCode, reqCallFunc)
                end
            end            
            acStxdVoApi:showSelectSellNumSD(self.shopInfo.price, canSellMaxNum, self.layerNum+1, selectCallback, isSelfShop, self.shopInfo)
        elseif tag == 6 then -- 领奖按钮
            if (self.log and next(self.log)) or (self.log2 and next(self.log2)) then
                local leftPropNum = 0
                local selfIncome = 0
                local tax = 0
                for k, v in pairs(self.log2) do
                    if v[4] then
                        leftPropNum = leftPropNum + v[4]
                    end
                    if v[2] then
                        selfIncome = selfIncome + v[2]
                    end
                end
                for k, v in pairs(self.log) do
                    tax = tax + v[2]
                end
                local function getCallback()
                    if self.btnReward then
                        self.btnReward:setVisible(false)
                    end
                    self.log = {}
                    self.log2 = {}
                    acStxdVoApi:resetIncomeLog()
                    self:refreshItemNode()
                    local function confirm()
                    end
                    local tipStr = getlocal("ac_stxd_incomeDesc", {leftPropNum, sellPropInfo.name, selfIncome, shopPropInfo.name, tax, shopPropInfo.name})
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),tipStr,nil,self.layerNum+1)
                end
                acStxdVoApi:receiveCoin(getCallback)
                -- getCallback()
            else
                G_showTipsDialog(getlocal("towerDefence_lbHook_noReward"))
            end
        end
    end

    -- 商店按钮
    local shopBtn = G_addBtn(sellBg,self.layerNum,ccp(54,bgH-208),"","ac_stxd_iconShop.png","ac_stxd_iconShop.png",btnClick,{anchorCcp=ccp(0.5, 0.5), tag=3, lbTag=101})
    -- local btnLb1 = tolua.cast(shopBtn:getChildByTag(101),"CCLabelTTF")
    -- if btnLb1 then
    --     btnLb1:setAnchorPoint(ccp(0.5, 0))
    --     btnLb1:setPosition(ccp(G_getW(shopBtn)/2+15, 4))
    -- end
    -- 串门按钮
    local visitBtn = G_addBtn(sellBg,self.layerNum,ccp(54,bgH-300),"","ac_stxd_iconVisit.png","ac_stxd_iconVisit.png",btnClick,{anchorCcp=ccp(0.5, 0.5), tag=4, lbTag=101})
    -- local btnLb2 = tolua.cast(visitBtn:getChildByTag(101),"CCLabelTTF")
    -- if btnLb2 then
    --     btnLb2:setAnchorPoint(ccp(0.5, 0))
    --     btnLb2:setPosition(ccp(G_getW(visitBtn)/2+15, 4))
    -- end
    -- 出售按钮
    local sellBtn, sellMenu = G_addBtn(sellBg,self.layerNum,ccp(G_getW(sellBg)/2, sellBtnY),getlocal("crazytank_btn_cs"),"newUI_btn4.png","newUI_btn4.png",btnClick,{anchorCcp=ccp(0.5, 0.5), tag=5})
    -- 价格
    local nodeW = 0
    local iconW = 40
    local priceNode=CCNode:create()
    priceNode:setAnchorPoint(ccp(0.5, 0.5))
    priceNode:setPosition(ccp(G_getPx(sellMenu), G_getPy(sellMenu) + 45))

    local shopItemIcon = G_addItem(priceNode,self.layerNum,ccp(nodeW, 0),iconW, shopPropInfo,{anchorCcp = ccp(0,0.5), isNoBg = true})
    nodeW = nodeW + iconW + 10
    local priceLb = G_addLb(priceNode, ccp(nodeW, 0), self.shopInfo.price, 18, {anchorCcp = ccp(0, 0.5)})
    nodeW = nodeW + G_getW(priceLb) + 10

    priceNode:setContentSize(CCSizeMake(nodeW, 1))
    sellBg:addChild(priceNode, 2)
    
    -- 领奖按钮
    local btnReward = G_addBtn(sellBg,self.layerNum,ccp(G_getW(sellBg)-40, bgH-200),"","ac_stxd_iconGift.png","ac_stxd_iconGift.png",btnClick,{anchorCcp=ccp(0.5, 0.5), scale=0.9, tag=6})
    G_addSp(btnReward, ccp(G_getW(btnReward)-15, G_getH(btnReward)-12), "newNumBg.png", {anchorCcp=ccp(0, 0), scale=1})
    btnReward:setVisible(false)
    G_addOneEff(btnReward, getCenterPoint(btnReward), 9, "ac_stxd_eff1_", {delay = 0.1, anchorCcp=ccp(0.5, 0.5), startIdx = 0, childNum=3, blendInfo={GL_SRC_ALPHA,GL_ONE}})
    self.btnReward = btnReward

    -- 团结礼包
    if base.tjlb ~= 0 then
        local function jumpFunc()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            G_closeAllCommonDialog()
            mainUiQuickBtn:showDailyHappy("tjlb")
        end
        local btn_tjlb,btn_tjlbMenu = G_addBtn(sellBg, self.layerNum, ccp(54, bgH-400), "", "tjlb_enterIcon.png", "tjlb_enterIcon.png", jumpFunc, {anchorCcp=ccp(0.5, 0.5),childNum = 1})
        local enterSp = G_addOneEff(btn_tjlb, ccp(G_getW(btn_tjlb)/2, G_getH(btn_tjlb)/2+15), 9, "ac_xzzz_tjlbEff", {anchorCcp=ccp(0.5, 0.5),delay=0.1,startIdx=0,blendInfo={GL_SRC_ALPHA, GL_ONE},scale=1})
        local lbBg = G_addSp(btn_tjlb, ccp(G_getW(btn_tjlb)/2, 27), "ac_cskf_lbBg.png", {anchorCcp=ccp(0.5, 1), childNum=2, noTouch=true})
        G_addLb(lbBg, getCenterPoint(lbBg), getlocal("activity_tjlb_title"), G_getLS(18, 16), {anchorCcp = ccp(0.5, 0.5),childNum=3,fColor=ccc3(255,227,122)})
    end
end

function acStxdTab1:rereshBtn()
    local function reqCallFunc(log, log2, hasRecord)
        if self.btnReward then
            self.btnReward:setVisible(hasRecord == true)  
        end
        self.log = log or {}
        self.log2 = log2 or {}
    end
    acStxdVoApi:getRecord(reqCallFunc)
end

function acStxdTab1:refreshItemNode()
    if self.itemNode and tolua.cast(self.itemNode, "CCNode") then
        self.itemNode:removeFromParentAndCleanup(true)
        self.itemNode = nil
    end

    -- 相关道具
    local itemNode=CCNode:create()
    itemNode:setAnchorPoint(ccp(0, 0.5))
    itemNode:setPosition(ccp(10, G_SH - 235))
    self.bgLayer:addChild(itemNode, 4)
    self.itemNode = itemNode

    local nodeW = 0
    
    -- 代币
    local iconSize = 40
    local shopPropInfo = acStxdVoApi:getShopPropInfo() 
    self.shopIcon,self.scale=G_getItemIcon(shopPropInfo, iconSize, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
    if self.shopIcon then
        -- 图标
        self.shopIcon:setAnchorPoint(ccp(0, 0.5))
        self.shopIcon:setPosition(ccp(nodeW, 0))
        self.shopIcon:setTouchPriority(-(self.layerNum-1)*20-3)
        itemNode:addChild(self.shopIcon,1)
        nodeW = nodeW + iconSize + 5
        
        -- 数量
        local ownNum = acStxdVoApi:getAcItemNum(shopPropInfo.key)
        self.numLb1 = G_addLb(itemNode, ccp(nodeW, self.shopIcon:getPositionY()), FormatNumber(ownNum), 20, {anchorCcp=ccp(0, 0.5), childNum=1})
        nodeW = nodeW + G_getW(self.numLb1) + 5 + 30

        -- 获取途径
        -- local getSp = G_addSp(itemNode, ccp(nodeW, shopIcon:getPositionY()), "newUI_plusBtn.png", {anchorCcp=ccp(0, 0.5), tag=k, layerNum=self.layerNum, callFun=getHandler, touchNum=2})
        -- nodeW = nodeW + G_getW(getSp) + 25
    end

    -- 零件
    local sellPropInfo = acStxdVoApi:getSellPropInfo()
    self.sellIcon,self.scale=G_getItemIcon(sellPropInfo, iconSize, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
    if self.sellIcon then
        -- 图标
        self.sellIcon:setAnchorPoint(ccp(0, 0.5))
        self.sellIcon:setPosition(ccp(nodeW, 0))
        self.sellIcon:setTouchPriority(-(self.layerNum-1)*20-3)
        itemNode:addChild(self.sellIcon,1)
        nodeW = nodeW + iconSize + 5
        
        -- 数量
        local ownNum = acStxdVoApi:getAcItemNum(sellPropInfo.key)
        self.numLb2 = G_addLb(itemNode, ccp(nodeW, self.sellIcon:getPositionY()), FormatNumber(ownNum), 20, {anchorCcp=ccp(0, 0.5), childNum=1})
        nodeW = nodeW + G_getW(self.numLb2) + 5

        -- 获取途径
        -- local getSp = G_addSp(itemNode, ccp(nodeW, sellIcon:getPositionY()), "newUI_plusBtn.png", {anchorCcp=ccp(0, 0.5), tag=k, layerNum=self.layerNum, callFun=getHandler, touchNum=2})
        -- nodeW = nodeW + G_getW(getSp) + 25
    end

    itemNode:setContentSize(CCSizeMake(nodeW,1))
end

function acStxdTab1:tick()
    -- 处理跨天刷新
    local nowWT = G_getWeeTs(base.serverTime)
    if self.refreshWt ~= nowWT then
        local function refreshReward()
            -- 刷新领奖按钮
            self:rereshBtn()
        end
        local function refreshFunc()
            self:reqShopData(self.curShopCode, refreshReward)
        end
        acStxdVoApi:requestInitData(refreshFunc)
        self.refreshWt = nowWT
    end
end

function acStxdTab1:dispose()
    local acAppear = acStxdVoApi:getAppear()
    G_rp("public/acXzzz/acXzzzEff")
    G_rp("public/acCskf/acCskfImages")

    G_rj("public/acStxd/acStxdV"..acAppear.."_bkg1.jpg")
    eventDispatcher:removeEventListener("stxd.logRefresh",self.uiListener)

    self.layerNum = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

