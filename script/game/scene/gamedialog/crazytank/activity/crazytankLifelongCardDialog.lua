--[[
	终身卡
]]

local crazytankLifelongCardDialog = class("crazytankLifelongCardDialog", smallDialog:new() )

function crazytankLifelongCardDialog:dispose()
    eventDispatcher:removeEventListener("overADay",self.listener)
    self.listener = nil

    eventDispatcher:removeEventListener("crazytank.lifelongcard", self.pushListener)
    self.pushListener = nil

    base:removeFromNeedRefresh(self)

    G_rp("public/crazytank/crazytank_grow_card", 1)

    crazytankVoApi:removeShowedDialog(self)

	self = nil
end


function crazytankLifelongCardDialog:ctor(layerNum)
    crazytankVoApi:addShowedDialog(self)

    G_ap("public/crazytank/crazytank_grow_card", 1, true)

	self.rewardList = {}
	self.rewardList[1] = {}
	self.rewardList[2] = {}
	self.rewardList[3] = {}

    self.isTouch=false
    self.isUseAmi=nil
    self.layerNum = layerNum

    local size = CCSizeMake(546, 850)
    local titleStr = getlocal("crazytank_giftlist_zs")
    local dialogBg, titleLb, closeBtn, closeMenu = G_CreateCrazytank_SmallDialog1(size, {titleStr }, handler(self, self.close), self.layerNum,{addBlackBg = true} )

    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=CCSizeMake(size.width,size.height)
    self:show()

    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true);

    sceneGame:addChild(self.dialogLayer,self.layerNum)

    self.btnNode = CCNode:create()
    self.bgLayer:addChild(self.btnNode)
    self.btnNode:setPosition(ccp( G_getW(self.bgLayer) * 0.5, 65))

    self:refreshBtn()

   	local py = G_getH(self.bgLayer) - 57
    --三个描述
    local bannerBg = G_addSp_noPlist(self.bgLayer, "public/crazytank/crazytank_accard_banner_zsk.png", ccp(G_getW(self.bgLayer) * 0.5, py),
    					 {anchorCcp = ccp(0.5, 1)})

    local tipLb1 = G_addLb(bannerBg, ccp(35 , 40), getlocal("crazytank_giftlist_zs_tip3"),
    					 G_getLS(24, 20), { zorder = 1, fColor = ccc3(190,173,152), bold = true, anchorCcp = ccp(0, 0.5)})
    G_addLb(bannerBg, ccp(G_getPx(tipLb1) + 1.5, G_getPy(tipLb1) - 1.5), getlocal("crazytank_giftlist_zs_tip3"),
                         G_getLS(24, 20), { fColor = G_ColorBlack, bold = true, anchorCcp = ccp(0, 0.5)})
    
    
    local tipLb2 = G_addLb(bannerBg, ccp(G_getPx(tipLb1), 80 ),getlocal("crazytank_giftlist_zs_tip2"),
    					 G_getLS(24, 20), {zorder = 1, fColor = ccc3(190,173,152),bold = true, anchorCcp = ccp(0, 0.5)})   
    G_addLb(bannerBg, ccp(G_getPx(tipLb2) + 1.5, G_getPy(tipLb2) -1.5 ),getlocal("crazytank_giftlist_zs_tip2"),
                             G_getLS(24, 20), {fColor = G_ColorBlack,bold = true, anchorCcp = ccp(0, 0.5)})   
    
    local tipLb3 = G_addLb(bannerBg, ccp(G_getPx(tipLb2), 120 ),getlocal("crazytank_giftlist_zs_tip1"),
    					 G_getLS(24, 20), {zorder = 1, fColor = ccc3(190,173,152),bold = true, anchorCcp = ccp(0, 0.5)})  
    G_addLb(bannerBg, ccp(G_getPx(tipLb3) + 1.5, G_getPy(tipLb3) -1.5 ),getlocal("crazytank_giftlist_zs_tip1"),
                             G_getLS(24, 20), {fColor = G_ColorBlack,bold = true, anchorCcp = ccp(0, 0.5)})  

    --卡
    local lb = G_addLb(bannerBg, ccp(G_getPx(tipLb1), 170 ),getlocal("crazytank_giftlist_zs"),
			G_getLS(35, 28), {zorder = 1, bold = true, anchorCcp = ccp(0, 0.5)})  

    G_addLb(bannerBg, ccp(G_getPx(lb) + 1.5, G_getPy(lb) - 1.5 ),getlocal("crazytank_giftlist_zs"),
            G_getLS(35, 28), { fColor = G_ColorBlack, bold = true, anchorCcp = ccp(0, 0.5)})  


    py = py - G_getH(bannerBg)
    --标题
    local titleSp = G_addSp3(self.bgLayer, ccp(G_getW(self.bgLayer) * 0.5, py) , "crazytank_accard_titlebg.png", {zorder = 1, anchorCcp = ccp(0.5,1)})
    G_addLb(titleSp, ccp(G_getW(titleSp) * 0.5, G_getH(titleSp) * 0.5 -1), getlocal("crazytank_giftlist_yk_qy"), 25, {bold = true, anchorCcp = Anchor.MiddleCenter})
    
    py = py - G_getH(titleSp)

    local height = py - 120
    local tvBgSize = CCSizeMake(G_getW(titleSp) -2, height)

    local tvBg = G_addScale9Sp2(self.bgLayer, ccp(G_getW(self.bgLayer)* 0.5, py) , "crazytank_dialog_kuang.png", CCRect(10, 10, 1, 1),
     					tvBgSize, { anchorCcp = ccp(0.5, 1)})
    tvBg:setOpacity(0)
    
    py = py - 30
    local buyTip = G_addWrapLb2(self.bgLayer, ccp(G_getW(self.bgLayer)* 0.5, py), 
    						getlocal("crazytank_giftlist_yk_tip"), G_getLS(22,18), G_getW(self.bgLayer)* 0.9 ,
    						{ bold = true, lbType = "center", fColor= ccc3(238,170,7), anchorCcp=ccp(0.5, 0.5)})
    

   
    local tvSize = CCSizeMake(G_getW(tvBg), G_getH(tvBg) - 70)

    local sizeFunc = function(idx, cellCount)
        local index = idx + 1
        local cellSize = nil
        if index == 3 then
            cellSize = CCSizeMake( G_getW(tvBg),  200)
        else
            cellSize = CCSizeMake( G_getW(tvBg),  55)
        end
        return cellSize
    end

    --普通
	self.tv = G_createTableView(tvSize, SizeOfTable(self.rewardList), sizeFunc, handler(self, self.tableCellAtIndex) )
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(0, 20)
    self.tv:setMaxDisToBottomOrTop(0)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    tvBg:addChild(self.tv)

    self.pushListener= function(event,data)
        self:refreshBtn()
    end
    eventDispatcher:addEventListener("crazytank.lifelongcard", self.pushListener)
    base:addNeedRefresh(self)

    local function listener(event,data)
        crazytankVoApi:sockRequest("get", {}, function ()
            self:refreshBtn()
        end)
    end
    self.listener = listener
    if(eventDispatcher:hasEventHandler("overADay",self.listener)==false)then
        eventDispatcher:addEventListener("overADay",self.listener)
    end 
end

function crazytankLifelongCardDialog:tableCellAtIndex(cell, cSize, idx, cellCount)
	local index = idx + 1
	local fontSize = G_getLS(21,18)
    local px = 50
    if index == 1 then
        local cellBg = G_addScale9Sp2(cell, ccp(cSize.width* 0.5, cSize.height * 0.5 ), "crazytank_accard_infobg.png", CCRect(200, 10, 1, 1), 
                            CCSizeMake(cSize.width, 48), {anchorCcp = ccp(0.5,0.5)})    

    	local lb = G_addLb(cellBg, ccp(px, G_getH(cellBg) * 0.5), getlocal("crazytank_giftlist_zs_gm"),
    					 fontSize, {bold = true, anchorCcp = ccp(0, 0.5)})
    
    	local gmStr = FormatNumber(self.cardData.gm)
    	px = px + G_getW(lb) + 5
    	local iconSp = G_addSp3(cellBg, ccp( px , G_getH(cellBg) * 0.5 ), "commonPropIcon_crazytank_p1.png", {scale = 0.4, anchorCcp = ccp(0,0.5)})
    	px = px + G_getW(iconSp,true) + 5

    	G_addLb(cellBg, ccp(px, G_getH(cellBg) * 0.5), gmStr,
    					 fontSize, {bold = true, anchorCcp = ccp(0, 0.5)})
    elseif index == 2 then
        local cellBg = G_addScale9Sp2(cell, ccp(cSize.width* 0.5, cSize.height * 0.5 ), "crazytank_accard_infobg.png", CCRect(200, 10, 1, 1), 
                            CCSizeMake(cSize.width, 48), {anchorCcp = ccp(0.5,0.5)})    

    	local lb = G_addLb(cellBg, ccp(px, G_getH(cellBg) * 0.5), getlocal("crazytank_giftlist_zs_r"),
    					 fontSize, {bold = true, anchorCcp = ccp(0, 0.5)})
    
    	local reward = FormatItem(self.cardData.r)[1]
    	px = px + G_getW(lb) + 5
    	local iconSp = G_addSp3(cellBg, ccp( px , G_getH(cellBg) * 0.5 ), reward.pic, { scale = 0.4, anchorCcp = ccp(0,0.5)})
    	px = px + G_getW(iconSp, true) + 5

    	G_addLb(cellBg, ccp(px, G_getH(cellBg) * 0.5), tostring(reward.num),
    					 fontSize, {bold = true, anchorCcp = ccp(0, 0.5)})
    elseif index == 3 then
        local cellBg = G_addScale9Sp2(cell, ccp(cSize.width* 0.5, cSize.height * 0.5), "crazytank_accard_infobg.png", 
                            CCRect(200, 10, 1, 1), CCSizeMake(cSize.width, cSize.height - 12), {anchorCcp = ccp(0.5, 0.5)})

        local titleLb = G_addLb(cellBg, ccp(px, G_getH(cellBg) - 25 ), getlocal("crazytank_giftlist_zs_sx"),
                            fontSize, {bold = true, anchorCcp = ccp(0, 0.5)})

        local attPy = G_getPy(titleLb) - 40
        local attPx = px + 20
        for attIndex, attKey in ipairs(self.cardData.sx) do
            local attValue = self.cardData.sxvalue[attIndex]
            local attStr = getlocal("crazytank_giftlist_zs_" .. attKey ) .. attValue
            G_addWrapLb2(cellBg, ccp( attPx , attPy), attStr, fontSize, G_getW(cellBg) - attPx ,
                            { bold = true, lbType = "left", anchorCcp=ccp(0, 0.5)})
            attPy = attPy - 30
        end
    end
end


function crazytankLifelongCardDialog:refreshBtn()
    self.rechargeId = nil
    self.btnNode:removeAllChildrenWithCleanup(true)
    self.btnBuy =nil

    local ret = crazytankVoApi:getLifelongCardData()
    self.cardData = ret.cardCfg
    self.haveCard = ret.haveCard
    self.canGetReward = ret.canGetReward

    if self.haveCard then --买卡了
        local str = nil
        if self.canGetReward then
            str = getlocal("daily_scene_get")
        else --已领取
            str = getlocal("activity_hadReward")
        end
        --领取按钮
        local btn = G_createBotton(self.btnNode, ccp( 0, 0), {str, G_getLS(30, 25), G_ColorBlack}, "acPlanegame_startBtn.png", "acPlanegame_startBtnDown.png", "acPlanegame_startBtn.png", function (...)
                crazytankVoApi:sockRequest("active.lcreward", {}, function(data)
                    if data.reward then
                        FormatItem2(data.reward, false, true) --飘奖励
                    end
                    local rewardTmp = FormatItem(self.cardData.r)[1]
                    --把军费加上
                    -- playerVoApi:setB1(crazytankVoApi:getB1() + rewardTmp.num )

                    self:refreshBtn()
                    
                    eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "resources"})
                end)
        end, 1, -(self.layerNum - 1) * 20 - 4, 5)

        if not self.canGetReward then
            btn:setEnabled(false)
        end

    else --没买

        local chargeId = self.cardData.pid
        local payNum = self.cardData.rmb
        local cost = self.cardData.gems
        local depid = self.cardData.depid
        local isMoney = G_isMoneyPurchase(depid)
        local payStr = nil
        if isMoney then
            if G_isGermony() then
                payNum = G_getSevengaMoneyByRechargeId(depid)
                payStr = G_getRechargeMoney(payNum)
                chargeId = depid
            else
                payStr = G_getRechargeMoney(payNum, chargeId)
            end
        else 
            payStr = getlocal("warTale_lb7", {cost})
        end

        self.btnStr = payStr
        --购买按钮
        self.btnBuy = G_createBotton(self.btnNode, ccp( 0, 0), {self.btnStr, G_getLS(30, 25), G_ColorBlack}, "acPlanegame_startBtn.png", "acPlanegame_startBtnDown.png", "acPlanegame_startBtn.png", function (...)

            if isMoney then
                --去充值
                G_rechargeHandler(chargeId, payNum, nil, self.layerNum + 1)
                --需要来个冷却倒计时
                self:setPurchaseCooling(chargeId)            
            else 
                --金币不足弹充值金币
                local gems = playerVoApi:getGems()
                if cost > gems then
                    GemsNotEnoughDialog(nil, nil, cost - gems, self.layerNum + 1, cost)
                else
                    local descTb = {getlocal("jxcard_res_operateTip3", {cost}), {nil, G_ColorYellowPro2, nil}}
                    G_showSecondConfirm(self.layerNum + 1, true, true, getlocal("dialog_title_prompt"), descTb, false, function ()
                        crazytankVoApi:sockRequest("active.buy", {id = chargeId}, function()
                            playerVoApi:setGems(playerVoApi:getGems() - cost)
                            local tipStr = getlocal("vip_tequanlibao_goumai_success")
                            --飘字
                            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
                                    tipStr, 28)

                            --把军费加上
                            -- playerVoApi:setB1(crazytankVoApi:getB1() + self.cardData.gm)

                            eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "resources"})
                        eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "tank.refresh"})
                            self:refreshBtn()
                        end)
                    end)
                end
            end 

        end, 1, -(self.layerNum - 1) * 20 - 4, 5)


        local purchaseCT = G_getMoneyPurchaseCT("crazytankMonthLifelongCard", chargeId)
        if base.serverTime < purchaseCT then
            self.rechargeId = chargeId
            self:tick()
        end
    end

end

function crazytankLifelongCardDialog:setPurchaseCooling(rechargeId)
    G_saveMoneyPurchaseCT("crazytankMonthLifelongCard", rechargeId, 300)
    self.rechargeId = rechargeId
    self:checkPurchaseCooling(rechargeId)
end

function crazytankLifelongCardDialog:checkPurchaseCooling(rechargeId)
    if(not self.btnBuy) then
        return
    end
    local rid = tostring(rechargeId)
    local btnLb =  tolua.cast(self.btnBuy:getChildByTag(101), "CCLabelTTF")
    if btnLb then
        local purchaseCT = G_getMoneyPurchaseCT("crazytankMonthLifelongCard", rid)
        if base.serverTime < purchaseCT then
            btnLb:setString(GetTimeStr(purchaseCT - base.serverTime))
            self.btnBuy:setEnabled(false)
            --冷却中
        else
            btnLb:setString(self.btnStr)
            self.btnBuy:setEnabled(true)
            --结束
            self.rechargeId = nil
        end
    end
end

function crazytankLifelongCardDialog:tick()
    if self and self.rechargeId then
        self:checkPurchaseCooling(self.rechargeId)
    end
end

return crazytankLifelongCardDialog