-- 花花僵尸 活动主界面  hhjs 移植代码  没改活动缩写
acHhjsDialog=commonDialog:new()

function acHhjsDialog:new()
    local nc={
    }
    setmetatable(nc,self)
    self.__index=self
    return nc
end

function acHhjsDialog:dispose()

    G_rp("public/lldj/lldj_smoke",1)
    G_rp("public/lldj/lldj3")

    G_rp("public/acHhjs/acHhjs_mainImage")

    eventDispatcher:removeEventListener("acHhjs.refresh", self.refreshListener)
    self.refreshListener = nil

    eventDispatcher:removeEventListener("overADay", self.overDayEventListener)
    self.overDayEventListener = nil
end

function acHhjsDialog:loadingData()

    self.panelLineBg:setVisible(false)

    local function showContent()
        self:initTableView()
    end
    acHhjsVoApi:sendRequest("get", {}, showContent)
end

function acHhjsDialog:initTableView()

    if self:checkCanRefresh() == false then
        do return end
    end

    local vo=acHhjsVoApi:getAcVo()

    self.verStr = ""
    if vo and vo.appear >= 2 then
        self.verStr = "_v"..vo.appear
    end

    G_ap("public/lldj/lldj_smoke", 1)
    G_ap("public/lldj/lldj3")
    G_ap("public/acHhjs/acHhjs_mainImage")

    G_addSp_noPlist(self.bgLayer, "public/acHhjs/acHhjs_mainBg"..self.verStr..".jpg", ccp(0, G_SH-80), {anchorCcp=ccp(0, 1), childNum=1})

    local timeStr = activityVoApi:getActivityTimeStr(vo.st, vo.et)
    G_addLb(self.bgLayer,ccp(G_SW*0.5,G_SH-120),timeStr,23,{anchorCcp=ccp(0.5,0.5)})

    local paramTb={nil,{acHhjsVoApi:getCfg("use"),acHhjsVoApi:getCfg("getp")[1],acHhjsVoApi:getCfg("use")},nil}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-50, G_SH-120), 3, "acHhjs_rule",{anchorCcp=ccp(0.5,0.5), paramTb=paramTb})

    local function fightFun()
        if not G_checkClickEnable() then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if acHhjsVoApi:acIsStop() then
            G_showTipsDialog(getlocal("acHhjs_actimelimit"))
            do return end
        end

        local heart = acHhjsVoApi:getHeart()
        if heart < acHhjsVoApi:getCfg().ct then
            G_showTipsDialog(getlocal("acHhjs_lackHeartTip"))
            do return end
        end

        acHhjsVoApi:sendRequest("use", {}, function (...)

            self:refreshHeart()
            self:refreshRecoveryTime()

            self:setHide()

            --使用体力成功后进去战斗
            acHhjsVoApi:showKillTruckDialog(self.layerNum + 2)

            --游戏参与人数打点
            -- G_dadianPlayerForOnce("acHczb_player", G_getWeeTs(base.serverTime))
            --游戏次数打点
            G_dadian2("acHhjs_gnum", 1)

        end)
    end
   local fightBtn = G_addSp(self.bgLayer, ccp(G_SW*0.5, G_SH-565), "acLldj_battleBg.png", {anchorCcp=ccp(0.5, 0.5), childNum=2, layerNum=self.layerNum, touchNum=2, callFun=fightFun})

    --烟雾
    local smokeSp = G_addSp(fightBtn, ccp(G_getW(fightBtn) * 0.5, G_getH(fightBtn) * 0.5 + 28), "lldj_smoke_0.png", {anchorCcp = ccp(0.5, 0.5)})
    --战斗的字
    local fightWordSp = G_addSp(fightBtn, ccp(G_getW(fightBtn) * 0.5, G_getH(fightBtn) * 0.5 + 10), "acLLdj_main_vs.png", {anchorCcp = ccp(0.5, 0.5)})

    --火苗动画 每秒10帧增加模式
    local pzArr = CCArray:create()
    for kk = 0, 14, 1 do
        local nameStr = "lldj_smoke_"..kk..".png"
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
        pzArr:addObject(frame)
    end
    local animation = CCAnimation:createWithSpriteFrames(pzArr)
    animation:setDelayPerUnit(0.07)
    local animate = CCAnimate:create(animation)
    smokeSp:runAction(CCRepeatForever:create(animate))

    --查看战斗掉落奖励
    -- self.dropRewardMagnifier = G_createMagnifier(fightBtn, ccp(G_getW(fightBtn) - 50 + G_getLS(0, 65), 50 + G_getLS(0, -20)), {callFun = function (...)
    --     local rpool = FormatItem(acHhjsVoApi:getCfg().pool, nil, true)
    --     local acHhjsSmallDialog = G_requireLua("game/scene/gamedialog/activityAndNote/acHhjsSmallDialog")
    --     acHhjsSmallDialog:showRewardPoolDialog(rpool, getlocal("super_weapon_challenge_reward_preview"), {rpooltip = getlocal("acHhjs_dropTip")}, self.layerNum + 2)
    -- end, scale = 1, layerNum=self.layerNum, touchNum=5, childNum=5})

    self.fightBtn = fightBtn

    self.heartTb = {}
    local heartBg = G_addSp(self.bgLayer, ccp(G_SW * 0.5, G_SH - 700), "acHhjs_heartBg"..self.verStr..".png", {anchorCcp = ccp(0.5, 0.5)})

    local maxHeart = acHhjsVoApi:getCfg().tl[1]
    local dw = 10
    local firstX = G_getCenterSx(G_getW(heartBg), 32, maxHeart, dw) - 20
    for k = 1, maxHeart do
        local heartEmptySp = G_addSp(heartBg, ccp(firstX + (k - 1) * (32 + dw), G_getH(heartBg) * 0.5 - 1), "acHhjs_heartIconBg.png", {anchorCcp = ccp(0.5, 0.5)})

        local heartSp = G_addSp(heartBg, ccp(G_getPx(heartEmptySp), G_getPy(heartEmptySp)), "acHhjs_heartIcon.png", {anchorCcp = ccp(0.5, 0.5)})

        self.heartTb[k] = heartSp
    end
    self:refreshHeart()

    self.heartRecoveryTipLb = G_addLb(self.bgLayer, ccp(G_SW * 0.5, G_getPy(heartBg) - 50), "", 22, {anchorCcp = ccp(0.5, 0.5)})

    --购买体力
    local heartAddBtn = G_addSp(heartBg, ccp(firstX + maxHeart * 32 + (maxHeart - 1) * dw + 10, G_getH(heartBg) * 0.5), "newUI_plusBtn.png", {anchorCcp = ccp(0.5, 0.5), callFun = function (...)

        self:buyEnergy()

    end, layerNum=self.layerNum, touchNum=5})

    -- local propItem = FormatItem(acHhjsVoApi:getCfg().prop)[1]

    local function showRankDialog()
        acHhjsVoApi:showRankDialog(self.layerNum+1)
    end
    local rankBtn = G_addSp(self.bgLayer, ccp(60, G_SH - 350), "acHhjs_btn1.png", {anchorCcp = ccp(0.5, 0.5), callFun = showRankDialog, layerNum=self.layerNum, touchNum=5})
    G_addWrapLb(rankBtn, ccp(G_getW(rankBtn) * 0.5, 15), getlocal("mainRank"), G_getLS(22, 18), 110, {anchorCcp = ccp(0.5, 1), fColor = G_ColorWhite, lbType = "center", lbTypeV = "top"})

    local function showRewardDialog()
        G_showRewardSmallDialog2(self.layerNum+1, acHhjsVoApi:getGameRewardPool(), nil, getlocal("ac_ryml_tab1"), nil, nil, 650, {showName=true,cellHeight = 160})
    end
    local rewardBtn = G_addSp(self.bgLayer, ccp(G_SW-60, G_SH - 350), "acHhjs_btn2.png", {anchorCcp = ccp(0.5, 0.5), callFun = showRewardDialog, layerNum=self.layerNum, touchNum=5})
    G_addWrapLb(rewardBtn, ccp(G_getW(rewardBtn) * 0.5, 15), getlocal("ac_ryml_tab1"), G_getLS(22, 18), 110, {anchorCcp = ccp(0.5, 1), fColor = G_ColorWhite, lbType = "center", lbTypeV = "top"})

    local function showTaskDialog()
        acHhjsVoApi:showTaskDialog(self.layerNum+1)
    end
    self.taskBtn = G_addSp(self.bgLayer, ccp(60, G_SH - 500), "acHhjs_btn3.png", {anchorCcp = ccp(0.5, 0.5), callFun = showTaskDialog, layerNum=self.layerNum, touchNum=5})
    G_addWrapLb(self.taskBtn, ccp(G_getW(self.taskBtn) * 0.5, 15), getlocal("task"), G_getLS(22, 18), 110, {anchorCcp = ccp(0.5, 1), fColor = G_ColorWhite, lbType = "center", lbTypeV = "top"})

    local propBg = G_addSp(self.bgLayer, ccp(G_SW - 60, G_SH - 500), "acHhjs_prop_a1.png", {anchorCcp = ccp(0.5, 0.5), callFun = function (...)

        self:buyProp()

    end, layerNum=self.layerNum, touchNum=5})
    -- local propIconSp = G_addSp(propBg, getCenterPoint(propBg), propItem.pic, {anchorCcp = ccp(0.5, 0.5)})
    local numBg = G_addScale9Sp(self.bgLayer, ccp(G_getPx(propBg), G_getPy(propBg) - 35), "acHhjs_prop_lbBg.png", CCRect(0, 0, 4, 19), CCSizeMake(80, 24), {anchorCcp = ccp(0.5, 0.5)})
    self.propNumLb = G_addLb(numBg, ccp(G_getW(numBg) * 0.5 - 15, G_getH(numBg) * 0.5), string.format("%d/%d", acHhjsVoApi:getProp(), acHhjsVoApi:getCfg().use), 18, {anchorCcp = ccp(0.5, 0.5), fColor = G_ColorWhite})
    local propgiveTipLb = G_addWrapLb(self.bgLayer, ccp(G_SW - 30, G_getPy(propBg) - G_getH(propBg) * 0.5 - 5), getlocal("acHhjs_propdrop", {acHhjsVoApi:getCfg().getp[1]}), G_getLS(20, 18), 140, {anchorCcp = Anchor.UpperRight, fColor = G_ColorWhite, lbType = "right", lbTypeV = "top", })
    local gemSp = G_addSp(self.bgLayer, ccp(G_getPx(propgiveTipLb), G_getPy(propgiveTipLb) - G_getH(propgiveTipLb) * 0.5), "IconGold.png", {anchorCcp = Anchor.MiddleLeft})
    gemSp:setScale(32 / G_getW(gemSp))
    local propgiveLb = G_addWrapLb(self.bgLayer, ccp(G_SW - 30, G_getPy(propgiveTipLb) - G_getH(propgiveTipLb) - 5), getlocal("acHhjs_propgive", {1}), G_getLS(18, 18), 140, {anchorCcp = Anchor.UpperRight, fColor = ccc3(230,243,154), lbType = "right", lbTypeV = "top", })

    --购买道具
    local propAddBtn = G_addSp(numBg, ccp(G_getW(numBg)-15, G_getPy(self.propNumLb)), "newUI_plusBtn.png", {anchorCcp = ccp(0.5, 0.5), callFun = function (...)

        self:buyProp()

    end, priority = -(self.layerNum - 1) * 20 - 5})

    self:refreshOthers()

    self.refreshListener = function (event, data)
        if data.action == "others" then
            self:refreshOthers()
        elseif data.action == "show" then
            self:setShow()

            acHhjsVoApi:sendRequest("get", {}, function ( ... )

            end)
        end
    end
    eventDispatcher:addEventListener("acHhjs.refresh", self.refreshListener)


    self.overDayEventListener = function ( ... )

        acHhjsVoApi:sendRequest("get", {}, function (...)
            
        end)
   
    end
    eventDispatcher:addEventListener("overADay", self.overDayEventListener)
end

function acHhjsDialog:refreshHeart()
    if self:checkCanRefresh() == false then
        do return end
    end
    local heart = acHhjsVoApi:getHeart()
    for k = 1, acHhjsVoApi:getCfg().tl[1] do
        local heartSp = tolua.cast(self.heartTb[k], "CCSprite")
        if heart >= k then
            heartSp:setVisible(true)
        else
            heartSp:setVisible(false)
        end
    end
    self.heart = heart
end

function acHhjsDialog:refreshRecoveryTime()
    if self:checkCanRefresh() == false then
        do return end
    end
    if self.heartRecoveryTipLb then
        local recoveryLeftTime = acHhjsVoApi:getHeartRecoveryLeftTime()
        if recoveryLeftTime > 0 then
            self.heartRecoveryTipLb:setVisible(true)
            self.heartRecoveryTipLb:setString(getlocal("acHhjs_heartRecoveryTip", {G_formatActiveDate(recoveryLeftTime)}))
        else
            self.heartRecoveryTipLb:setVisible(false)
        end
        local heart = acHhjsVoApi:getHeart()
        if heart ~= self.heart then
            self:refreshHeart()
        end
        self.heart = heart
    end
end

function acHhjsDialog:refreshOthers()
    if self:checkCanRefresh() == false then
        do return end
    end
    if self.propNumLb and tolua.cast(self.propNumLb, "CCLabelTTF") then
        self.propNumLb:setString(string.format("%d/%d", acHhjsVoApi:getProp(), acHhjsVoApi:getCfg().use))
    end
end

function acHhjsDialog:buyEnergy()
    if acHhjsVoApi:acIsStop() then
        G_showTipsDialog(getlocal("acHhjs_actimelimit"))
        do return end
    end
    local heart = acHhjsVoApi:getHeart()
    if heart >= acHhjsVoApi:getCfg().tl[1] then
        G_showTipsDialog(getlocal("acHhjs_fullHeartTip"))
        do return end
    end

    local cost = acHhjsVoApi:getHeartBuyCost()
    local gems = playerVoApi:getGems()
    if gems < cost then
        GemsNotEnoughDialog(nil, nil, cost - playerVoApi:getGems(), self.layerNum, cost)
        do return end
    end

    local function sureFun()

        acHhjsVoApi:sendRequest("buyenergy", {}, function (...)

            G_showTipsDialog(getlocal("acHhjs_buyHeartSuccessfull"))

            self:refreshHeart()
            self:refreshOthers()
            self:refreshRecoveryTime()

        end)

    end

    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureFun,getlocal("dialog_title_prompt"),getlocal("acHhjs_buyHeartTip", {cost, 1}),nil,self.layerNum+1,nil,nil,nil,getlocal("confirm"),getlocal("cancel"))
end

function acHhjsDialog:buyProp()
    if acHhjsVoApi:acIsStop() then
        G_showTipsDialog(getlocal("acHhjs_actimelimit"))
        do return end
    end
    local propItem = FormatItem(acHhjsVoApi:getCfg().prop)[1]

    local propNum = acHhjsVoApi:getProp()
    if propNum >= acHhjsVoApi:getCfg().use then
        G_showTipsDialog(getlocal("acHhjs_fullpropTip"))
        do return end
    end

    local cost = acHhjsVoApi:getCfg().getp[2]
    local gems = playerVoApi:getGems()
    if gems < cost then
        GemsNotEnoughDialog(nil, nil, cost - playerVoApi:getGems(), self.layerNum+1, cost)
        do return end
    end

    local function sureFun()

        acHhjsVoApi:sendRequest("buyprop", {}, function (...)

            G_showTipsDialog(getlocal("vip_tequanlibao_goumai_success"))

            self:refreshOthers()

        end)

    end

    local costItem = {pic="IconGold.png", name=getlocal("gem"), num=cost}
    G_showBuyPropSD(self.layerNum+1,propItem,costItem,sureFun)
    -- smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureFun,getlocal("dialog_title_prompt"),getlocal("acHhjs_buyPropTip", {cost, propItem.name}),nil,self.layerNum+1,nil,nil,nil,getlocal("confirm"),getlocal("cancel"))
end

function acHhjsDialog:setShow()
    self.bgLayer:setVisible(true)
end

function acHhjsDialog:setHide()
    self.bgLayer:setVisible(false)
end

function acHhjsDialog:tick()
    
    if self:checkCanRefresh() == false then
        do return end
    end

    if acHhjsVoApi:isEnd() then
        self:close()
        G_closeAllCommonDialog()
        do return end
    end

    if self.timeLb and tolua.cast(self.timeLb, "CCLabelTTF") then
        self.timeLb:setString(acHhjsVoApi:getTimeStr())
    end

    self:refreshRecoveryTime()

    if self.taskBtn and tolua.cast(self.taskBtn, "LuaCCSprite") then
        if acHhjsVoApi:checkTaskCanReward() == false then
            G_removeRedPointSp(self.taskBtn)
        else
            G_addRedPointSp(self.taskBtn,ccp(68,77))
        end
    end
end
