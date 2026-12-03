-- 礼包
acJjzbTab3=commonDialog:new()

function acJjzbTab3:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end

function acJjzbTab3:dispose()
    self.layerNum = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil

end

function acJjzbTab3:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self.enterTs = G_getWeeTs(base.serverTime)
    
    self:initTableView()

    return self.bgLayer
end

function acJjzbTab3:initTableView()
    -- banner
    G_addSp(self.bgLayer, ccp(G_SW/2, G_SH-80), "ac_jjzb_banner.jpg", {layerNum=self.layerNum, touchNum=5, anchorCcp=ccp(0.5, 1), childNum=1})

    local sy=G_SH-178
    local fontSize = G_getLS(20, 18)

    -- 活动时间
    local timeStr1 = acJjzbVoApi:getTimeStr()
    local timeLabel1 = G_addLb(self.bgLayer, ccp(G_SW/2, sy), getlocal("activity_timeLabel")..":", fontSize, {anchorCcp=ccp(0.5, 0),childNum=12,fColor=G_subTitleColor})
    local timeLabel11 = G_addLb(self.bgLayer, ccp(G_SW/2, sy), timeStr1, fontSize, {anchorCcp=ccp(0.5, 1),childNum=12})
    -- i
    local cfg = acJjzbVoApi:getAcCfg()
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-20, G_SH-180), 7, "ac_jjzb_info", {touchNum=6,anchorCcp=ccp(1, 0.5), paramTb={{}, {}}, childNum=12})

    self:updateUI()
end

function acJjzbTab3:refreshTopGift()
    if self ~= nil and self.giftNode ~= nil then
        self.giftNode:stopAllActions()
		self.giftNode:removeFromParentAndCleanup(true)
		self.giftNode = nil
	end
    local giftNode = CCNode:create()
    giftNode:setAnchorPoint(ccp(0, 0))
    giftNode:setPosition(ccp(0, 0))
    giftNode:setContentSize(CCSizeMake(G_SW, G_SH))
    self.bgLayer:addChild(giftNode, 1)

    -- 底图
    local backSprite = G_addSp(giftNode, ccp(G_SW/2, G_SH-580), "ac_jjzb_cellBg.png", {anchorCcp=ccp(0.5, 0), childNum=2, layerNum=self.layerNum, touchNum=5})
    local bkgH = G_getH(backSprite)
    -- title
    G_addLb(backSprite, ccp(15, bkgH-21), getlocal("ac_jjzb_lb_giftSpecial"), G_getLS(20, 18), {anchorCcp=ccp(0, 0.5),childNum=1})
    -- 道具
    local rewards = FormatItem(acJjzbVoApi:getAcCfg("spGift"), nil, true)
    local iconW, iconY = 90, 100
    for k, v in pairs(rewards) do
        G_addItem(backSprite, self.layerNum, ccp(20 + (k-1)*(iconW+5) + iconW/2, iconY), iconW, v, {isShowNum=true,anchorCcp=ccp(0.5,0.5),childNum=2,showFdj=true,touchNum=6,numSize=17})
    end
    -- 按钮
    local btnPic = "newUI_btn4.png"
    local hasGot = acJjzbVoApi:isGetSpecialReward()

    local btnStr = getlocal("daily_scene_get")
    if hasGot == 1 then
        btnStr = getlocal("activity_hadReward")
    end

    local gList = acJjzbVoApi:getAcCfg("giftList")
    local canGet = true
    for k, v in pairs(gList) do
        local buyFlag = acJjzbVoApi:getGiftFlag(v.i)
        if buyFlag == 0 then
            canGet = false
            do break end
        end
    end

    local function getReward()
        if G_checkClickEnable() == false then
            do
                return
            end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local function reqCallBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.jjzb then
                acJjzbVoApi:updateData(sData.data.jjzb) 
        
                if sData.data.reward then
                    FormatItem2(sData.data.reward, true, true)
                end
                        
                if self.parent and self.parent.update then
                    self.parent:update()
                end
            end
        end
        socketHelper:jjzb_reward(reqCallBack)
    end
    local btnR = G_addBtn(backSprite,self.layerNum,ccp(G_getW(backSprite)-85, iconY),btnStr,btnPic,btnPic,getReward,{anchorCcp=ccp(0.5,0.5),touchNum=6, scale=0.9})
    if hasGot == 1 or canGet == false then
        btnR:setEnabled(false)
    end

    -- 描述
    G_addWrapLb(backSprite, ccp(G_getW(backSprite)/2, 20), getlocal("ac_jjzb_lb_giftDesc"), G_getLS(20, 18), G_getW(backSprite)-20, {anchorCcp=ccp(0.5, 0.5), lbType="center", fColor=ccc3(243, 209, 92), childNum=2})

    self.giftNode = giftNode
end

function acJjzbTab3:updateUI()
    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == true then
        -- 特殊礼包
        self:refreshTopGift()
        -- tv
        local cfg = acJjzbVoApi:getAcCfg()
        self.giftList = G_clone(cfg.giftList)

        for k, v in pairs(self.giftList) do
            local buyFlag = acJjzbVoApi:getGiftFlag(v.i)
            if (buyFlag == 0 and v.t == 1) or (v.t == 3 and buyFlag == 1) then
                v.sortIdx = v.i
            elseif buyFlag == 2 then
                v.sortIdx = v.i + 1000
            else
                v.sortIdx = v.i + 100
            end
        end

        local function sortFunc(a,b)
            return a.sortIdx < b.sortIdx
        end
        table.sort(self.giftList, sortFunc)

        if self.tv == nil then
            local function tvCallBack(...)
                return self:eventHandler(...)
            end
            local hd = LuaEventHandler:createHandler(tvCallBack)
            self.tv = LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW, G_SH - 580 - 20),nil)
            self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
            self.tv:setPosition(ccp(0, 20))
            self.bgLayer:addChild(self.tv,5)
        else
            self.tv:reloadData()
        end
        
        self:refreshRedPoint()
    end
end

function acJjzbTab3:eventHandler(handler,fn,idx,cel)
    local cellW, cellH = G_SW, 160
    if fn=="numberOfCellsInTableView" then
        return #self.giftList
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(cellW, cellH)
    elseif fn=="tableCellAtIndex" then

        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellIdx = idx + 1
        local giftCfg = self.giftList[cellIdx]
        -- 底
        local bkg = G_addScale9Sp(cell, ccp(cellW/2, cellH), "bagItemBg2.png", CCRect(310, 110, 34, 1), CCSizeMake(cellW-20, cellH-3), {anchorCcp=ccp(0.5,1)})
        -- 标题
		local titleBg = G_addSp(bkg,ccp(0,G_getH(bkg)-3),"newUI_taskTitleBg.png",{anchorCcp=ccp(0,1)})
		local titleLb = G_addLb(titleBg, ccp(15, G_getH(titleBg)/2), getlocal("ac_jjzb_lb_gift"..giftCfg.i), G_getLS(20, 18), {anchorCcp=ccp(0,0.5), childNum=1})

        -- 奖励
        local rewards = FormatItem(giftCfg.r, nil, true)
        local iconW, iconY = 90, 55
        for k, v in pairs(rewards) do
            G_addItem(bkg, self.layerNum, ccp(20 + (k-1)*(iconW+5) + iconW/2, iconY), iconW, v, {isShowNum=true,anchorCcp=ccp(0.5,0.5),childNum=2,showFdj=true,touchNum=3,numSize=17})
        end

        -- 按钮
        local buyFlag = acJjzbVoApi:getGiftFlag(giftCfg.i) -- buyFlag -- 0 没买 1 买了直购奖励没领 2 直购奖励已领取
        local btnStr = ""
        local btnPic = "newUI_btn4.png"
        local gType = giftCfg.t -- t=礼包类型 1免费 2钻石 3直购
        if buyFlag == 2 then
            btnStr = getlocal("activity_hadReward")
        elseif buyFlag == 1 then
            btnPic = "newUI_btn6.png"
            btnStr = getlocal("daily_scene_get")
        else
            if gType == 1 then
                btnPic = "newUI_btn6.png"
                btnStr = getlocal("daily_scene_get")
            elseif gType == 2 then
                btnStr = getlocal("buy")
            elseif gType == 3 then
                local RMBTb = vipVoApi:gotoRecharge_forZeroPay(nil, nil,true)
                local moneyNum = RMBTb[giftCfg.rechargeCN].rmb
                local payCfg=G_getPayCfg("platCfgStoreCfg")
                local mType=payCfg.moneyType[GetMoneyName()]
                if G_checkPlatIsUs()==true then
                    moneyNum=G_getMoneyName(giftCfg.rechargeNA)
                elseif G_isZhCN() == false then
                    moneyNum=G_getMoney_new(giftCfg.rechargeGEM)
                end
                btnStr = getlocal("ac_dybjj_lb1",{moneyNum,mType})
            end
        end
        local function buyFunc()
            if G_checkClickEnable() == false then
                do
                    return
                end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            if buyFlag == 1 or (buyFlag == 0 and (gType == 1 or gType == 2)) then

                local function realGet()
                    local function reqCallBack(fn,data)
                        local ret,sData=base:checkServerData(data)
                        if ret==true and sData.data.jjzb then
                            acJjzbVoApi:updateData(sData.data.jjzb) 
            
                            if sData.data.reward then
                                FormatItem2(sData.data.reward, true, true)
                            end
                            
                            if self.parent and self.parent.update then
                                self.parent:update()
                            end
                        end
                    end
                    socketHelper:jjzb_giftReward(giftCfg.i,reqCallBack)
                end

                if gType == 2 then
                    G_checkGem(giftCfg.c,getlocal("ac_jhxg_lb4",{giftCfg.c}),self.layerNum + 2, realGet)
                else
                    realGet()
                end
            elseif buyFlag == 0 then
                local parStr=(zgmatchCfg.jjzb + giftCfg.rechargeCN - 1).."_"..giftCfg.i
                if G_checkPlatIsUs()==true then
                    parStr=(zgmatchCfg.jjzb + giftCfg.rechargeNA - 1).."_"..giftCfg.i
                elseif G_isZhCN() == false then
                    parStr=(zgmatchCfg.jjzb + giftCfg.rechargeGEM - 1).."_"..giftCfg.i
                end
                if G_curPlatName() == "0" then
                    -- local function callBack()
                    --     G_closeAllCommonDialog()
                    -- end
                    -- acTzjhVoApi:testCharge(parStr, callBack)
                else
                    if G_checkPlatIsUs()==true then
                        G_goZeroPay(giftCfg.rechargeNA, parStr, self.layerNum)
                    elseif G_isZhCN() == false then
                        G_goZeroPay(giftCfg.rechargeGEM, parStr, self.layerNum)
                    else
                        vipVoApi:gotoRecharge_forZeroPay(giftCfg.rechargeCN, parStr)
                    end
                    G_closeAllCommonDialog()
                end
            end
        end
        local btnScale = 0.9
        local btnX, btnY = G_getW(bkg)-85, 57
        local btnBuy = G_addBtn(bkg,self.layerNum,ccp(btnX, btnY),btnStr,btnPic,btnPic,buyFunc,{anchorCcp=ccp(0.5,0.5), touchNum=3, scale=btnScale})
        if buyFlag == 2 then -- 已领奖
            btnBuy:setEnabled(false)
        end

        -- VIP点数
        if buyFlag == 0 and gType == 3 then
            local vipY = btnY-40

            local vipNode = CCNode:create()
            vipNode:setAnchorPoint(ccp(0.5, 0.5))
            vipNode:setPosition(ccp(btnX, vipY))
            local nodeW = 0

            local vipPic = G_addSp(vipNode, ccp(nodeW, 0), "vipPoint.png",{scale=0.4, anchorCcp=ccp(0, 0.5)})
            nodeW = nodeW + G_getW(vipPic)*0.4 + 5

            local vp = giftCfg.vipPointCN
            if G_checkPlatIsUs()==true then
                vp = giftCfg.vipPointNA
            elseif G_isZhCN() == false then
                vp = giftCfg.vipPointGEM
            end
            local vpLb = G_addLb(vipNode, ccp(nodeW, 0), vp, 20, {anchorCcp=ccp(0, 0.5)})
            nodeW = nodeW + G_getW(vpLb)

            vipNode:setContentSize(CCSizeMake(nodeW, 1))
            bkg:addChild(vipNode, 3)
        end
        if gType == 2 then -- 钻石购买
            G_addSp(bkg, ccp(btnX-5, btnY+40), "IconGold.png", {anchorCcp=ccp(1,0.5), childNum=1})
            local costLb = G_addLb(bkg, ccp(btnX-5, btnY+40), giftCfg.c, 20, {anchorCcp=ccp(0,0.5), childNum=2})
            if giftCfg.c > playerVoApi:getGems() then
                costLb:setColor(G_ColorRed)
                btnBuy:setEnabled(false)
            end
        end

        return cell
    elseif fn=="ccTouchBegan" then
        isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end

function acJjzbTab3:refreshRedPoint()
    
end

function acJjzbTab3:tick()
    -- 刷新页签红点
    if self and G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == true then
        if self.enterTs ~= G_getWeeTs(base.serverTime) and acJjzbVoApi and acJjzbVoApi:isToday() == false then
            self:updateUI()
            self.enterTs = G_getWeeTs(base.serverTime)
        end
    end
end