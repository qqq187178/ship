crazytankJFActiveSD=newSmallDialog:new()

function crazytankJFActiveSD:new()
    local nc={
        tabIdx = 1,
    }
    setmetatable(nc,self)
    self.__index=self

    return nc
end

-- 初始化内容，继承之后重写这个方法就行
function crazytankJFActiveSD:initContent()
    crazytankVoApi:addShowedDialog(self)
    -- G_ap("public/crazytank/crazytank_boss")
    base:addNeedRefresh(self)

    if not crazytankVoApi:isJFActiveFree() then
        crazytankVoApi:setJFActiveOpenType(true)
    end


    -- if(self.jfRefreshListener==nil)then
	-- 	local function listener(event,data)
	-- 		self:refresh()
	-- 	end
	-- 	self.jfRefreshListener=listener
	-- 	eventDispatcher:addEventListener("user.pay",self.jfRefreshListener)
	-- end
    if(self.autoBoxRefreshListener==nil)then
		local function listener(event,data)
			self:refresh()
		end
		self.autoBoxRefreshListener=listener
		eventDispatcher:addEventListener("crazytank.JFActive.refresh",self.autoBoxRefreshListener)
	end

    self.bgLayer:setOpacity(0)
    self.titleBg:setOpacity(0)
    self.closeBtnItem:setPosition(9999,9999)

    local bgWidth = self.bgLayer:getContentSize().width
    local bgHeight = self.bgLayer:getContentSize().height
    self.bgWidth = bgWidth
    self.bgHeight = bgHeight

    G_addScale9Sp2(self.bgLayer, ccp(bgWidth/2, bgHeight/2), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_SW, G_SH), {anchorCcp = ccp(0.5,0.5), opacity = 255*0.05,zorder=0})
    local bgSprie=G_addScale9Sp2(self.bgLayer, ccp(bgWidth/2, bgHeight/2 + 60), "crazyActive_JF_bg.png", CCRect(263, 75, 2, 2), CCSizeMake(bgWidth, bgHeight), {anchorCcp = ccp(0.5,0.5), priority = -(self.layerNum - 1) * 20 - 3, zorder = 1, scale = 0.85})
    G_addWrapLb2(bgSprie, ccp(G_getW(bgSprie)/2,G_getH(bgSprie)-55), getlocal("crazyactive_JF_title"), G_getLS(36, 34),210, {anchorCcp = ccp(0.5,0.5), hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter})
    G_addWrapLb2(bgSprie, ccp(G_getW(bgSprie)/2,-320), getlocal("ac_xly_clickCloseTip"), G_getLS(22, 16)/0.85,G_SW-40, {anchorCcp = ccp(0.5,0.5), hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter,fColor = ccc3(132,132,132)})
    G_addOneEff(bgSprie, ccp(G_getW(bgSprie)/2,G_getH(bgSprie)/2), 9, "crazyBoss_JFActiveAni_", {startIdx = 0,delay = 0.1, isOne = false,isblend=true,blendInfo={GL_SRC_ALPHA,GL_ONE},childNum=3,scale=2})
    local saleBg = G_addSp3(bgSprie, ccp(590,280), "crazytank_saleBg.png", {anchorCcp = ccp(0.5,0.5),scale = 1.1,childNum = 2})
    G_addLb(saleBg, ccp(G_getW(saleBg)/2,63), getlocal("crazyactive_JF_lb6"), G_getLS(18,16), {anchorCcp = ccp(0.5,0.5)})
    G_addLb(saleBg, ccp(G_getW(saleBg)/2,40), "1300%", 24, {anchorCcp = ccp(0.5,0.5)})

    local activeCfg = crazytankVoApi:getActivityCfg()
    local zgTb = {activeCfg.boxfreeb1[1].pid,activeCfg.boxfreeb1[1].rmb,activeCfg.boxfreeb1[1].gems}
    if G_isGermony() then
        zgTb = {activeCfg.boxfreeb1[1].depid,G_getSevengaMoneyByRechargeId(activeCfg.boxfreeb1[1].depid),activeCfg.boxfreeb1[1].gems}
    end

    local function buySP()
        local vo = crazytankVoApi:getActiveVo()
        local curBoxNum = vo.JFData.c
        local needBoxNum = activeCfg.boxopennum1[vo.JFData.s][vo.JFData.n].num
        local canGetNum = FormatItem(activeCfg.boxopennum1[vo.JFData.s][vo.JFData.n].r)[1].num
        if curBoxNum < needBoxNum then
            -- smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("crazyactive_JF_lb1",{math.max(0,needBoxNum-curBoxNum)}), 30)
            G_showTipsDialog(getlocal("crazyactive_JF_lb1",{math.max(0,needBoxNum-curBoxNum)}))
            return
        end
        local purchaseCT = G_getMoneyPurchaseCT("ctJFActive", zgTb[1])
        if base.serverTime < purchaseCT then
            do
                return
            end
        end
        zgm = zgTb
        if G_isMoneyPurchase(zgm[1]) then --国内用这个方式
            self:setPurchaseCooling(zgm[1])
            --去充值
            G_rechargeHandler(zgm[1], zgm[2], nil, self.layerNum)
        else
            local chargeGems = zgm[3]
            local gems = playerVoApi:getGems()
            if chargeGems > gems then
                GemsNotEnoughDialog(nil, nil, chargeGems - gems, self.layerNum + 1, chargeGems, nil)
                do return end
            end
            G_dailyConfirm("ctJFActive.buyconfirm", getlocal("jxcard_res_operateTip3", {chargeGems}), function ()
                crazytankVoApi:sockRequest("active.buy", {id = zgm[1]}, function(data)
                    playerVoApi:setGems(playerVoApi:getGems() - zgm[3])
                    local tipStr = getlocal("vip_tequanlibao_goumai_success")
                    if data.reward then
                        FormatItem2(data.reward, false, true)
                    end
                    --飘字
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
                            tipStr, 28)
                    G_SyncData(function ()
                        self:refresh()
                    end)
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
        btnStr1 = showMoney
    else
        btnStr1 = getlocal("warTale_lb7",{zgTb[3]})
    end

    btnEnable = true
    self.buyBtnLb = btnStr1
    local btnPos = ccp(self.bgWidth/2, -110)
    local btnfSize = G_getLS(24,16) / 0.85
    self.buyBtn = G_addBtn(self.bgLayer, self.layerNum+1, btnPos, btnStr1, "crazyActive_JF_ZGBtn0.png", "crazyActive_JF_ZGBtn1.png", buySP, {scale = 0.85,anchorCcp=ccp(0.5,0.5),lbTag=74751,touchNum=13,fsize=btnfSize, clickWait=true, childNum = 6})
    tolua.cast(self.buyBtn:getChildByTag(74751),"CCLabelTTF"):setColor(ccc3(0,0,0))
    self.buyBtn:setEnabled(btnEnable)
    -- local saleBg = G_addSp3(self.buyBtn, ccp(G_getW(self.buyBtn),G_getH(self.buyBtn)-15), "crazyActive_JF_saleBg.png", {anchorCcp = ccp(0.5,0.5),scale = 1.1,childNum = 2})
    -- G_addSp3(saleBg, ccp(25,55), "commonPropIcon_crazytank_p1.png", {anchorCcp = ccp(0.5,0.5),scale = 0.65/1.1,childNum = 2})
    -- G_addLb(saleBg, ccp(53,45), getlocal("crazyactive_JF_lb4",{activeCfg.boxfreeb1[1].rate}), 18/1.1, {anchorCcp = ccp(0.5,0.5)})

    local function freeDraw()
        local vo = crazytankVoApi:getActiveVo()
        local curBoxNum = vo.JFData.c
        local needBoxNum = activeCfg.boxopennum1[vo.JFData.s][vo.JFData.n].num
        if curBoxNum < needBoxNum then
            G_showTipsDialog(getlocal("crazyactive_JF_lb1",{math.max(0,needBoxNum-curBoxNum)}))
            return
        end
        local function socketCallback(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true then
                if sData and sData.data then
                    crazytankVoApi:updateActiveData(sData.data)
                    if sData.data.reward then
                        FormatItem2(sData.data.reward, false, true)
                    end
                    if sData.data.reward and sData.data.reward.u and sData.data.reward.u.b1 then
                        -- playerVoApi:setB1(crazytankVoApi:getB1() + tonumber(sData.data.reward.u.b1))
                    end
                    self:refresh()
                end
            end
        end
        socketHelper:getJFReward(socketCallback)
    end
    self.freeBtn = G_addBtn(self.bgLayer, self.layerNum+1, ccp(self.bgWidth/2, -110), getlocal("daily_scene_get"), "crazyActive_JF_freeBtn0.png", "crazyActive_JF_freeBtn1.png", freeDraw, {scale = 0.85,anchorCcp=ccp(0.5,0.5),clickWait=true, lbTag=74751,touchNum=13,fsize=btnfSize, childNum = 6})
    tolua.cast(self.freeBtn:getChildByTag(74751),"CCLabelTTF"):setColor(ccc3(0,0,0))
    self:checkPurchaseCooling(zgTb[1])
    self:refresh()
    G_addScale9Sp2(self.bgLayer, ccp(self.bgWidth/2-150, -110), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_SW, 80), {anchorCcp = ccp(0.5,0.5), opacity = 0, priority = -(self.layerNum)*20-12, callFun = function ()end})
    G_addScale9Sp2(self.freeBtn, ccp(G_getW(self.freeBtn)/2, G_getH(self.freeBtn)/2), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_getW(self.freeBtn), G_getH(self.freeBtn)), {anchorCcp = ccp(0.5,0.5), opacity = 0, priority = -(self.layerNum)*20-13, callFun = freeDraw})
    G_addScale9Sp2(self.buyBtn, ccp(G_getW(self.buyBtn)/2, G_getH(self.buyBtn)/2), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_getW(self.buyBtn), G_getH(self.buyBtn)), {anchorCcp = ccp(0.5,0.5), opacity = 0, priority = -(self.layerNum)*20-13, callFun = buySP})
end

function crazytankJFActiveSD:refresh()
    if self ~= nil and self.thisNode ~= nil then
		self.thisNode:removeFromParentAndCleanup(true)
		self.thisNode = nil
	end

    self.thisNode = CCNode:create()
	self.thisNode:setPosition(0,0)
	self.bgLayer:addChild(self.thisNode,5)

    local activeCfg = crazytankVoApi:getActivityCfg()
    local vo = crazytankVoApi:getActiveVo()
    local reward = {u={{}}}
    reward.u[1][activeCfg.boxfreeb1[1].item] = 1

    local curBoxNum = vo.JFData.c
    local needBoxNum = activeCfg.boxopennum1[vo.JFData.s][vo.JFData.n].num
    local canGetNum = FormatItem(activeCfg.boxopennum1[vo.JFData.s][vo.JFData.n].r)[1].num
    AddProgramTimer(self.thisNode, ccp(self.bgWidth/2, 80), 11, 22, curBoxNum.."/"..needBoxNum, "crazyActive_JF_proBgNew.png", "crazyActive_JF_proBarNew.png", 33, 1)
    taskPro = tolua.cast(self.thisNode:getChildByTag(11), "CCProgressTimer")
    taskPro:setPercentage(curBoxNum/needBoxNum*100)
    tolua.cast(taskPro:getChildByTag(22), "CCProgressTimer"):setScaleX(1/1)
    G_addSp3(self.thisNode, ccp(self.bgWidth/2-205, 80), "crazyBoss_box.png", {anchorCcp = ccp(0.5,0.5),scale = 1.35,childNum = 2,childNum = 5})

    if curBoxNum < needBoxNum then
        self.freeBtn:setEnabled(false)
        self.buyBtn:setEnabled(false)
    else
        self.freeBtn:setEnabled(true)
        self.buyBtn:setEnabled(true)
    end

    local tempLb = G_addWrapLb2(self.thisNode, ccp(self.bgWidth/2+150, -160), getlocal("crazyactive_JF_lb3",{canGetNum}), G_getLS(20, 18), G_SW-40, {lbType = "center",anchorCcp = ccp(0.5,0.5), fColor = G_ColorOrange2})
    -- G_addSp3(tempLb, ccp(G_getW(tempLb),G_getH(tempLb)/2), "commonPropIcon_crazytank_p1.png", {anchorCcp = ccp(0,0.5),scale = 0.35,childNum = 2})

    local tempLb2 = G_addLb(self.thisNode, ccp(self.bgWidth/2-150, -160), getlocal("crazyactive_JF_lb2",{canGetNum}), G_getLS(20, 18),{anchorCcp = ccp(0.5,0.5), fColor = G_ColorOrange2})
    G_addSp3(tempLb2, ccp(G_getW(tempLb2),G_getH(tempLb2)/2), "commonPropIcon_crazytank_p1.png", {anchorCcp = ccp(0,0.5),scale = 0.35,childNum = 2})

    local zgTb = {activeCfg.boxfreeb1[1].pid,activeCfg.boxfreeb1[1].rmb,activeCfg.boxfreeb1[1].gems}
    if G_isGermony() then
        zgTb = {activeCfg.boxfreeb1[1].depid,G_getSevengaMoneyByRechargeId(activeCfg.boxfreeb1[1].depid),activeCfg.boxfreeb1[1].gems}
    end
    self:checkPurchaseCooling(zgTb[1])
    -- G_addWrapLb2(self.thisNode, ccp(self.bgWidth/2,65), getlocal("crazyactive_JF_lb1",{math.max(0,needBoxNum-curBoxNum)}), G_getLS(22, 16),270, {anchorCcp = ccp(0.5,1), hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentTop})
    if curBoxNum < needBoxNum then
        G_addRichLabel(self.thisNode, ccp(self.bgWidth/2,55), getlocal("crazyactive_JF_lb1",{math.max(0,needBoxNum-curBoxNum)}), {anchorCcp=ccp(0.5,1), color = { nil ,G_ColorOrange2,nil ,G_ColorOrange2 }, fw = G_SW - 40, ft = G_getLS(22, 16), kAlignment = kCCTextAlignmentCenter})
    end

    if activeCfg.boxopennum1[vo.JFData.s][vo.JFData.n].free == 0 then
        self.freeBtn:setPositionY(75)
        self.buyBtn:setPositionY(-9999)
        tempLb2:setPosition(ccp(self.bgWidth/2, -95))
        tempLb:setPosition(ccp(9999,9999))
    else
        self.buyBtn:setPositionY(76)
        self.freeBtn:setPositionY(-9999)
        tempLb:setPosition(ccp(self.bgWidth/2, -95))
        tempLb2:setPosition(ccp(9999,9999))
    end
end

function crazytankJFActiveSD:tick() 
    local activeCfg = crazytankVoApi:getActivityCfg()
    local zgTb = {activeCfg.boxfreeb1[1].pid,activeCfg.boxfreeb1[1].rmb,activeCfg.boxfreeb1[1].gems}
    if G_isGermony() then
        zgTb = {activeCfg.boxfreeb1[1].depid,G_getSevengaMoneyByRechargeId(activeCfg.boxfreeb1[1].depid),activeCfg.boxfreeb1[1].gems}
    end
    self:checkPurchaseCooling(zgTb[1])
end

function crazytankJFActiveSD:setPurchaseCooling(rechargeId)
    G_saveMoneyPurchaseCT("ctJFActive", rechargeId, 120)
    self:checkPurchaseCooling(rechargeId)
end

function crazytankJFActiveSD:checkPurchaseCooling(rechargeId)
    local buyBtn = self.buyBtn
    local freeBtn = self.freeBtn
    if not buyBtn or not tolua.cast(buyBtn, "CCMenuItemSprite") then
        return
    end
    buyBtn = tolua.cast(buyBtn, "CCMenuItemSprite")
    local btnLb = tolua.cast(buyBtn:getChildByTag(74751), "CCLabelTTF")
    if btnLb then
        local purchaseCT = G_getMoneyPurchaseCT("ctJFActive", rechargeId)
        if base.serverTime < purchaseCT then
            btnLb:setString(GetTimeStr(purchaseCT - base.serverTime))
            buyBtn:setEnabled(false)
            if freeBtn and tolua.cast(freeBtn, "CCMenuItemSprite") then
                freeBtn:setEnabled(false)
            end
            --冷却中
        else
            btnLb:setString(self.buyBtnLb)
            local vo = crazytankVoApi:getActiveVo()
            local activeCfg = crazytankVoApi:getActivityCfg()
            local curBoxNum = vo.JFData.c
            local needBoxNum = activeCfg.boxopennum1[vo.JFData.s][vo.JFData.n].num
            if curBoxNum < needBoxNum then
                freeBtn:setEnabled(false)
                buyBtn:setEnabled(false)
            else
                freeBtn:setEnabled(true)
                buyBtn:setEnabled(true)
            end
        end
    end
end

function crazytankJFActiveSD:disposeOther() 
    base:removeFromNeedRefresh(self)
    crazytankVoApi:removeShowedDialog(self)
    -- if self.jfRefreshListener then
	-- 	eventDispatcher:removeEventListener("user.pay",self.jfRefreshListener)
	-- 	self.jfRefreshListener = nil
	-- end
    if self.autoBoxRefreshListener then
		eventDispatcher:removeEventListener("crazytank.JFActive.refresh",self.autoBoxRefreshListener)
		self.autoBoxRefreshListener = nil
	end
    -- G_rp("public/crazytank/crazytank_boss")
    eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "treasurebox_refresh"})
    eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "resources"})
end