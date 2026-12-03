crazytankBattlePassRZGSD=newSmallDialog:new()

function crazytankBattlePassRZGSD:new(tabIdx)
    local nc={
        tabIdx = tabIdx,
    }
    setmetatable(nc,self)
    self.__index=self
    return nc
end

-- 初始化内容，继承之后重写这个方法就行
function crazytankBattlePassRZGSD:initContent()
    crazytankVoApi:addShowedDialog(self)
    base:addNeedRefresh(self)
    self.dialogWidth = self.bgLayer:getContentSize().width
    self.dialogHeight = self.bgLayer:getContentSize().height

    local vo = crazytankVoApi:getActiveVo()
    local activeCfg = crazytankVoApi:getActivityCfg()
    local temp1,temp2 = crazytankVoApi:checkBattlePassState(1)
    local cfgTb = {}
    self.buyBtnTb = {}
    self.buyBtnLb = {}
    for i = 1, temp2 - 1, 1 do
        if vo.bp1VIPTb and vo.bp1VIPTb["k"..i] ~= 1 then
            table.insert(cfgTb,i)
        end
    end
    self.cfgTb = cfgTb
    local cellPosY = self.dialogHeight - 80
    for k, v in pairs(cfgTb) do
        local rewardNum = 0
        for kk, vv in pairs(activeCfg.aclvlist[v]) do
            if vv.num <= vo.bp1LvLog["d"..v] then
                rewardNum = kk
            else
                break
            end
        end
        if rewardNum > 0 then
            local tempTb = {}
            for i = 1,rewardNum, 1 do
                table.insert(tempTb,G_clone(activeCfg.aclvlist[v][i].gems))
            end
            local rewardTb = FormatItem(G_mergeAllRewards(tempTb))
            
            local cellBg = G_addSp3(self.bgLayer, ccp(self.dialogWidth/2,cellPosY), "ctbp1_RZGCellBg.png", {anchorCcp = ccp(0.5,1),scale = 1,childNum = 2})
            G_addWrapLb2(cellBg, ccp(25,62), getlocal("crazytank_battlePass_lb2",{v}), G_getLS(22, 16), 70,{anchorCcp = ccp(0,0.5)})
            G_addScale9Sp2(cellBg, ccp(0,0), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(90, cellBg:getContentSize().height), {anchorCcp = ccp(0,0), opacity = 0, priority = -(self.layerNum-1)*20-6, callFun = function ()end})
            G_addScale9Sp2(cellBg, ccp(cellBg:getContentSize().width,0), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(150, cellBg:getContentSize().height), {anchorCcp = ccp(1,0), opacity = 0, priority = -(self.layerNum-1)*20-6, callFun = function ()end})

            local cellWidth,cellHeight = 75,cellBg:getContentSize().height
            local cellNum = SizeOfTable(rewardTb)
            local listTv
            -- 显示部队列表
            local function showStoneTvCallBack(handler,fn,idx,cel)
                if fn=="numberOfCellsInTableView" then
                    return cellNum
                elseif fn=="tableCellSizeForIndex" then
                    return CCSizeMake(cellWidth,cellHeight)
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
                    local iconSp = G_getItemIcon2(rewardTb[idx+1], 68, true, self.layerNum+1, checkTvScroll, {isFixBg = true, anchorCcp = Anchor.MiddleLeft, priority = -(self.layerNum - 1) * 20 - 3})
                    iconSp:setPosition(0,cellHeight/2)
                    cell:addChild(iconSp)

                    return cell
                elseif fn=="ccTouchBegan" then
                    return true
                elseif fn=="ccTouchMoved" then
                elseif fn=="ccTouchEnded"  then
                end
            end
            local hd1= LuaEventHandler:createHandler(showStoneTvCallBack)
            listTv=LuaCCTableView:createHorizontalWithEventHandler(hd1,CCSizeMake(cellBg:getContentSize().width-250,cellHeight),nil)
            listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
            listTv:setAnchorPoint(ccp(0,0))
            listTv:setPosition(90,0)
            listTv:setMaxDisToBottomOrTop(80)
            cellBg:addChild(listTv)

            cellPosY = cellPosY - 98
            local spCfg = activeCfg.aclv[v]
            local zgTb = {spCfg.pid,spCfg.rmb,spCfg.gems}
            if G_isGermony() then
                zgTb = {spCfg.depid,G_getSevengaMoneyByRechargeId(spCfg.depid),spCfg.gems}
            end
            local function buySP()
                if vo.bp1VIPTb and vo.bp1VIPTb["k"..v] == 1 then
                    do
                        return
                    end
                end
                zgm = zgTb
                if G_isMoneyPurchase(zgm[1]) then --国内用这个方式
                    local function callback()
                        self:closeNew()
                        if self.dataTb.callFunc then
                            self.dataTb.callFunc()
                        end
                    end
                    self:setPurchaseCooling(zgm[1])
                    --去充值
                    G_rechargeHandler(zgm[1], zgm[2], nil, self.layerNum)
                    callback()
                else
                    local chargeGems = zgm[3]
                    local gems = playerVoApi:getGems()
                    if chargeGems > gems then
                        GemsNotEnoughDialog(nil, nil, chargeGems - gems, self.layerNum + 1, chargeGems, nil)
                        do return end
                    end
                    G_dailyConfirm("ctbp.buyconfirm", getlocal("jxcard_res_operateTip3", {chargeGems}), function ()
                        crazytankVoApi:buy(zgm[1], zgm[3], function ()
                            G_SyncData(function ()
                                G_showTipsDialog(getlocal("vip_tequanlibao_goumai_success"))
                            end)
                            self:closeNew()
                            if self.dataTb.callFunc then
                                self.dataTb.callFunc()
                            end
                        end)
                    end, self.layerNum + 1)
                end
            end
            local btnStr1,btnEnable
            if G_isMoneyPurchase(zgTb[1]) then
                local showMoney = G_getRechargeMoney(zgTb[2], zgTb[1])
                if G_isGermony() then
                    showMoney = G_getRechargeMoney(G_getSevengaMoneyByRechargeId(zgTb[1]))
                end
                btnStr1 = getlocal("crazytank_giftlist_cz_unlock",{showMoney})
                if G_isZhCNorZhTW() == false then
                    btnStr1 = showMoney
                end
            else
                btnStr1 = getlocal("crazytank_giftlist_cz_unlock",{getlocal("warTale_lb7",{zgTb[3]})})
            end
            btnEnable = true
            local buyBtn = G_addBtn(cellBg, self.layerNum, ccp(G_getW(cellBg)-30,G_getH(cellBg)/2), btnStr1, "ctbp1_RZGBtn.png", "ctbp1_RZGBtn.png", buySP, {anchorCcp=ccp(1,0.5),lbTag=74751,touchNum=9,clickWait=true, })
            self.buyBtnLb[zgTb[1]] = btnStr1
            self.buyBtnTb[zgTb[1]] = buyBtn
        end
    end
end

function crazytankBattlePassRZGSD:disposeOther() 
    base:removeFromNeedRefresh(self)
    eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "treasurebox_refresh"})
    eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "resources"})
end

function crazytankBattlePassRZGSD:tick() 
    if self.cfgTb then
        local activeCfg = crazytankVoApi:getActivityCfg()
        for k, v in pairs(self.cfgTb) do
            self:checkPurchaseCooling(activeCfg.aclv[v].pid)
        end
    end
end

function crazytankBattlePassRZGSD:setPurchaseCooling(rechargeId)
    G_saveMoneyPurchaseCT("ctbp", rechargeId,300)
    self:checkPurchaseCooling(rechargeId)
end

function crazytankBattlePassRZGSD:checkPurchaseCooling(rechargeId)
    if self.buyBtnTb == nil then
        return
    end
    local buyBtn = self.buyBtnTb[rechargeId]
    if not buyBtn or not tolua.cast(buyBtn, "CCMenuItemSprite") then
        return
    end
    buyBtn = tolua.cast(buyBtn, "CCMenuItemSprite")
    local btnLb = tolua.cast(buyBtn:getChildByTag(74751), "CCLabelTTF")
    if btnLb then
        local purchaseCT = G_getMoneyPurchaseCT("ctbp", rechargeId)
        if base.serverTime < purchaseCT then
            btnLb:setString(GetTimeStr(purchaseCT - base.serverTime))
            buyBtn:setEnabled(false)
            --冷却中
        else
            btnLb:setString(self.buyBtnLb[rechargeId] or "")
            buyBtn:setEnabled(true)
        end
    end
end