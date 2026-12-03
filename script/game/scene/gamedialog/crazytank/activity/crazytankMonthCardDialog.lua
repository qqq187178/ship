--[[
	月卡
]]

local crazytankMonthCardDialog = class("crazytankMonthCardDialog", smallDialog:new() )

function crazytankMonthCardDialog:dispose()
    eventDispatcher:removeEventListener("overADay",self.listener)
    self.listener = nil

    eventDispatcher:removeEventListener("crazytank.monthcard.push",self.pushListener)
    base:removeFromNeedRefresh(self)

    G_rp("public/crazytank/crazytank_grow_card", 1)
    crazytankVoApi:removeShowedDialog(self)

	self = nil
end


function crazytankMonthCardDialog:ctor(layerNum)
    crazytankVoApi:addShowedDialog(self)

    G_ap("public/crazytank/crazytank_grow_card", 1, true)

	self.rewardList = {}
	self.rewardList[1] = {}
	self.rewardList[2] = {}
	self.rewardList[3] = {}
	self.rewardList[4] = {}

    self.isTouch=false
    self.isUseAmi=nil
    self.layerNum = layerNum

    local size = CCSizeMake(546, 850)
    local titleStr = getlocal("crazytank_giftlist_yk")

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
    --banner
    local bannerBg = G_addSp_noPlist(self.bgLayer, "public/crazytank/crazytank_accard_banner_yk.png", ccp(G_getW(self.bgLayer) * 0.5, py),
    					 {anchorCcp = ccp(0.5, 1)})

    local titleLb = G_addLb(bannerBg, ccp(35, 145), getlocal("crazytank_giftlist_yk"),
                         G_getLS(40, 35), { zorder = 1,  anchorCcp = ccp(0, 0)})
    G_addLb(bannerBg, ccp(G_getPx(titleLb) + 1, G_getPy(titleLb) - 1), getlocal("crazytank_giftlist_yk"),
                             G_getLS(40, 35), { fColor = G_ColorBlack, anchorCcp = ccp(0, 0)})

    local tipLb1 = G_addLb(bannerBg, ccp(35 , 70), getlocal("crazytank_giftlist_yk_tip2"),
    					 G_getLS(23, 20), {zorder = 1, fColor = ccc3(180,205,226),  anchorCcp = ccp(0, 0)})
    
    G_addLb(bannerBg, ccp(G_getPx(tipLb1) +1, G_getPy(tipLb1) - 1), getlocal("crazytank_giftlist_yk_tip2"),
                         G_getLS(23, 20), { fColor = G_ColorBlack,  anchorCcp = ccp(0, 0)})
    

    local tipLb2 = G_addLb(bannerBg, ccp(35, 105 ),getlocal("crazytank_giftlist_yk_tip1", {self.cardData.day}),
    					 G_getLS(23, 20), {zorder = 1, fColor = ccc3(180,205,226),  anchorCcp = ccp(0, 0)})   
    G_addLb(bannerBg, ccp(G_getPx(tipLb2) + 1, G_getPy(tipLb2) - 1),getlocal("crazytank_giftlist_yk_tip1", {self.cardData.day}),
                        G_getLS(23, 20), {fColor = G_ColorBlack, anchorCcp = ccp(0, 0)})   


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
    						{ bold = true, lbType = "center", fColor= ccc3(189,138,28), anchorCcp=ccp(0.5, 0.5)})
    

    local cellSize = CCSizeMake( G_getW(tvBg),  65)
    local tvSize = CCSizeMake(G_getW(tvBg), G_getH(tvBg) - 80)
    --普通
	self.tv = G_createTableView(tvSize, SizeOfTable(self.rewardList), cellSize, handler(self, self.tableCellAtIndex) )
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(0, 10)
    self.tv:setMaxDisToBottomOrTop(0)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    tvBg:addChild(self.tv)

    self.pushListener= function(event,data)
        eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "resources"})
        self:refreshBtn()
    end
    eventDispatcher:addEventListener("crazytank.monthcard.push",self.pushListener) 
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

function crazytankMonthCardDialog:tableCellAtIndex(cell, cSize, idx, cellCount)
	local index = idx + 1
	local fontSize = G_getLS(22,18)
    
    local cellBg = G_addScale9Sp2(cell, ccp(cSize.width* 0.5, cSize.height * 0.5 ), "crazytank_accard_infobg.png", CCRect(200, 10, 1, 1), 
                        CCSizeMake(cSize.width, 48), {anchorCcp = ccp(0.5,0.5)})
        
    local px = 50
    if index == 1 then
    	local lb = G_addLb(cellBg, ccp(px, G_getH(cellBg) * 0.5), getlocal("crazytank_giftlist_yk_gm"),
    					 fontSize, {bold = true, anchorCcp = ccp(0, 0.5)})
    
    	local gmStr = FormatNumber(self.cardData.gm)
    	px = px + G_getW(lb) + 5
    	local iconSp = G_addSp3(cellBg, ccp( px , G_getH(cellBg) * 0.5 ), "commonPropIcon_crazytank_p1.png", {scale = 0.4, anchorCcp = ccp(0,0.5)})
    	px = px + G_getW(iconSp,true) + 5

    	G_addLb(cellBg, ccp(px, G_getH(cellBg) * 0.5), gmStr,
    					 fontSize, {bold = true, anchorCcp = ccp(0, 0.5)})

    elseif index == 2 then
    	G_addLb(cellBg, ccp(px, G_getH(cellBg) * 0.5), getlocal("crazytank_giftlist_yk_mountslot", {self.cardData.mountslot}),
    					 fontSize, {bold = true, anchorCcp = ccp(0, 0.5)})
    elseif index == 3 then
    	G_addLb(cellBg, ccp(px, G_getH(cellBg) * 0.5), getlocal("crazytank_giftlist_yk_wingexp", {self.cardData.wingexp}),
    					 fontSize, {bold = true, anchorCcp = ccp(0, 0.5)})
    elseif index == 4 then
    	local lb = G_addLb(cellBg, ccp(px, G_getH(cellBg) * 0.5), getlocal("crazytank_giftlist_yk_r"),
    					 fontSize, {bold = true, anchorCcp = ccp(0, 0.5)})
    
    	local reward = FormatItem(self.cardData.r)[1]
    	px = px + G_getW(lb) + 5
    	local iconSp = G_addSp3(cellBg, ccp( px , G_getH(cellBg) * 0.5 ), "crazytank_accard_reward_box.png", {anchorCcp = ccp(0,0.5)})
    	px = px + G_getW(iconSp) + 5

    	G_addLb(cellBg, ccp(px, G_getH(cellBg) * 0.5), tostring(reward.num),
    					 fontSize, {bold = true, anchorCcp = ccp(0, 0.5)})
    end
end


function crazytankMonthCardDialog:refreshBtn()
    self.rechargeId = nil
    self.btnNode:removeAllChildrenWithCleanup(true)
    self.btnBuy =nil
    if self.leftTimeBg and tolua.cast(self.leftTimeBg, "CCScale9Sprite") then
        self.leftTimeBg:removeFromParentAndCleanup(true)
    end
    self.leftTimeBg = nil
    self.leftTimeLb = nil

    local ret = crazytankVoApi:getMonthCardData()
    self.cardData = ret.cardCfg
    self.haveCard = ret.haveCard
    self.canGetReward = ret.canGetReward
    self.endTime = ret.endTime

    if self.haveCard then --买卡了
        local str = nil
        if self.canGetReward then
            str = getlocal("daily_scene_get")
        else --已领取
            str = getlocal("activity_hadReward")
        end
        --领取按钮
        local btn = G_createBotton(self.btnNode, ccp( 0, 0), {str, G_getLS(30, 25), G_ColorBlack}, "acPlanegame_startBtn.png", "acPlanegame_startBtnDown.png", "acPlanegame_startBtn.png", function (...)
                crazytankVoApi:sockRequest("active.mcreward", {}, function(data)
                    if data.reward then
                        FormatItem2(data.reward, false, true) --飘奖励
                    end

                    -- --把奖励加上
                    -- playerVoApi:setB1(crazytankVoApi:getB1() + self.cardData.gm) 

                    crazytankVoApi:sockRequest("get", {}, function ()
                        self:refreshBtn()
                        
                        eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "treasurebox_refresh"})
                        eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "resources"})
                    end)
                end)
        end, 1, -(self.layerNum - 1) * 20 - 4, 5)

        if not self.canGetReward then
            btn:setEnabled(false)
        end

        --倒计时
        self.leftTimeBg = G_addScale9Sp2(self.bgLayer, ccp(G_getW(self.bgLayer) * 0.5, G_getH(self.bgLayer) - 82), "BlackBg.png", CCRect(2, 2, 2, 2), CCSizeMake(542, 30), {anchorCcp = ccp(0.5, 0.5), zorder = 2, opacity = 0.35 * 255})
        self.leftTimeLb = G_addLb(self.leftTimeBg, getCenterPoint(self.leftTimeBg)," ",G_getLS(23, 23), {bold = true, anchorCcp = ccp(0.5, 0.5)}) 
    else --没买

        local chargeId = self.cardData.pid
        local payNum = self.cardData.rmb
        local cost = self.cardData.gems
        local isMoneyPurchase = G_isMoneyPurchase(chargeId)
        local payStr = ""
        if isMoneyPurchase then
            payStr = G_getRechargeMoney(payNum, chargeId)
        else 
            payStr = getlocal("warTale_lb7", {cost})
        end

        self.btnStr = payStr
        --购买按钮
        self.btnBuy = G_createBotton(self.btnNode, ccp( 0, 0), {self.btnStr, G_getLS(30, 25), G_ColorBlack}, "acPlanegame_startBtn.png", "acPlanegame_startBtnDown.png", "acPlanegame_startBtn.png", function (...)

            if isMoneyPurchase then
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
                            
                            eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "resources"})
                            self:refreshBtn()
                        end)
                    end)
                end
            end 

        end, 1, -(self.layerNum - 1) * 20 - 4, 5)
    end

    self:refreshTime()
end

function crazytankMonthCardDialog:setPurchaseCooling(rechargeId)
    G_saveMoneyPurchaseCT("crazytankMonthCard", rechargeId)
    self.rechargeId = rechargeId
    self:checkPurchaseCooling(rechargeId)
end

function crazytankMonthCardDialog:checkPurchaseCooling(rechargeId)
    if(not self.btnBuy) then
        return
    end
    local rid = tostring(rechargeId)
    local btnLb =  tolua.cast(self.btnBuy:getChildByTag(101), "CCLabelTTF")
    if btnLb then
        local purchaseCT = G_getMoneyPurchaseCT("crazytankMonthCard", rid)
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

function crazytankMonthCardDialog:tick()
    if self and self.rechargeId then
        self:checkPurchaseCooling(self.rechargeId)
    end

    self:refreshTime()
end

function crazytankMonthCardDialog:refreshTime()
    if self.leftTimeLb and tolua.cast(self.leftTimeLb, "CCLabelTTF") and self.haveCard and self.endTime then
        local leftTime = self.endTime - base.serverTime
        if leftTime < 0 then
            self:refreshBtn()
        else
            -- local day = math.floor(leftTime / (3600 * 24))
            local timeStr = getlocal("crazytank_upgradelefttime", {GetTimeForItemStrState(leftTime)}) 
            self.leftTimeLb:setString(timeStr)            
        end
    end
end

return crazytankMonthCardDialog