-- 异星转换器 特权界面
acYxzhqPriDialog=commonDialog:new()

function acYxzhqPriDialog:new(callFunc)
    local nc={
    }
    setmetatable(nc,self)
    self.__index=self
    nc.callFunc_getR = callFunc

    G_ap("public/acYzrq/acYzrqImages")


    return nc
end

function acYxzhqPriDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    if self.bgLayer then
        self.bgLayer:setOpacity(0)
    end
    if self.closeBtnItem then
        self.closeBtnItem:setOpacity(0)
    end

    -- 点旁边关闭界面用的
    local function touchFunc()
        if self.callFunc then
            self.callFunc()
        end
        self:close()
    end
    local botBg = G_addScale9Sp(self.bgLayer, ccp(0, 0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0,0), childNum=1, layerNum=self.layerNum, touchNum=1, callFun=touchFunc})

    -- 礼包展示
    self:initContent()

end

function acYxzhqPriDialog:initContent()
    local contentBg = G_addSp_noPlist(self.bgLayer, "public/acYxzhq/ac_yxzhq_sdBg.png", ccp(G_SW/2, G_SH/2+60), {anchorCcp=ccp(0.5, 0.5), childNum=2, scale=1, touchNum=2, layerNum=self.layerNum, opacity=255})
    self.contentBg = contentBg

    local lbX = 365
    -- 特权标题
    local titleLb = G_addWrapLb(contentBg, ccp(lbX, G_getH(contentBg)-117), getlocal("ac_yxzhq_lb_priTitle"), G_getLS(42, 22), 330, {anchorCcp=ccp(0.5, 0.5), childNum=2, lbType="center", isBold=true, fColor=ccc3(255, 247, 203)})
    titleLb:setRotationX(10)
    local titleLb1 = G_addWrapLb(contentBg, ccp(lbX+2, G_getH(contentBg)-117-2), getlocal("ac_yxzhq_lb_priTitle"), G_getLS(42, 22), 330, {anchorCcp=ccp(0.5, 0.5), childNum=1, lbType="center", isBold=true, fColor=ccc3(64, 35, 14)})
    titleLb1:setRotationX(10)
    -- 特权描述
    local priCfg = acYxzhqVoApi:getZgCfg()
    local descStr1 = getlocal("ac_yxzhq_lb_priDesc1", {priCfg.down*100})
    local descStr2 = getlocal("ac_yxzhq_lb_priDesc2", {priCfg.increase})
    local descLb1 = G_addWrapLb(contentBg, ccp(315, G_getH(contentBg)-200), descStr1, G_getLS(20, 16), 280, {anchorCcp=ccp(0, 0.5), childNum=2, lbType="center"})
    local descLb2 = G_addWrapLb(contentBg, ccp(descLb1:getPositionX(), G_getH(contentBg)-239), descStr2, G_getLS(20, 16), 280, {anchorCcp=ccp(0, 0.5), childNum=2, lbType="center"})
    -- 奖励展示
    local rTb = FormatItem(priCfg.reward)
    local iconW = 80
    local iconY = 80
    local iconInterval = 17
    local beginX = (510 - (#rTb)*iconW - (#rTb-1)*iconInterval)/2 + iconW/2 + 56
    for k, v in pairs(rTb) do
        -- 道具图标、数量
        local touchIcon = G_addItem(contentBg, self.layerNum, ccp(beginX + (k-1)*(iconW+iconInterval), iconY), iconW, v, {anchorCcp=ccp(0.5,0.5),touchNum=4,isShowNum=true})
    end

    -- 奖励标题
    G_addWrapLb(contentBg, ccp(310, G_getH(contentBg)-300), getlocal("ac_jzzz_lb14"), G_getLS(20, 18), 500, {anchorCcp=ccp(0.5, 0.5), childNum=2, lbType="center",fColor=ccc3(255, 247, 203)})

    -- 关闭界面的描述
    G_addLb(contentBg, ccp(G_getW(contentBg)/2, -135), getlocal("ac_kxdllj_lb1"), G_getLS(24, 20), {anchorCcp=ccp(0.5, 1)})

    -- 刷新按钮展示
    self:refreshChargeBtn()
end

function acYxzhqPriDialog:refreshChargeBtn()
    if self.btnBg and tolua.cast(self.btnBg, "LuaCCScale9Sprite") then
        self.btnBg:removeFromParentAndCleanup(true)
        self.btnBg = nil
    end
    local btnBg = G_addScale9Sp(self.contentBg, ccp(0, 0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_getW(self.contentBg), G_getH(self.contentBg)), {anchorCcp=ccp(0, 0), childNum=1, layerNum=self.layerNum, touchNum=2, opacity=0})
    self.btnBg = btnBg

    local btnX, btnY = 320, -50
    local flag, rFlag = acYxzhqVoApi:getPriUnlockFlag()
    local zgCfg = acYxzhqVoApi:getZgCfg()

    -- 按钮
    local function btnHandler(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local flagTemp, rFlagTemp = acYxzhqVoApi:getPriUnlockFlag()
        if flagTemp == 0 then -- 充值
            local priceCN = zgCfg.rechargeCN
            local priceDE = zgCfg.rechargeGER
            local parStr=(zgmatchCfg.yxzhq+priceCN-1).."_1"
            if G_curPlatName()=="0" then
                ------- 直购测试接口 --------
                local function callBack()
                    G_closeAllCommonDialog()
                end
                    socketHelper:jzpy_testPay(parStr,callBack)
                ----- 直购测试接口 --------
            else
                if G_isGermony() == true then
                    parStr=(zgmatchCfg.yxzhq+priceDE-1).."_1"
                    G_goZeroPay(priceDE,parStr,self.layerNum+1)
                else
                    vipVoApi:gotoRecharge_forZeroPay(priceCN, parStr)
                end
                G_closeAllCommonDialog()
            end
        elseif flagTemp == 1 and rFlagTemp == 0 then -- 领充值奖励
            local function refreshFunc()
                if G_checkCanRrefreshAfterRequest(self) == true then
                    self:refreshChargeBtn()
                    if self.callFunc_getR then
                        self.callFunc_getR()
                    end
                end
            end
            acYxzhqVoApi:getZGReward(refreshFunc)
        end
    end

    local btnPic = "ac_yzrq_btnCharge.png"
    local lbColor = ccc3(74, 38, 0)

    local payCfg=G_getPayCfg("platCfgStoreCfg")
    local mType=payCfg.moneyType[GetMoneyName()]
    local RMBTb = vipVoApi:gotoRecharge_forZeroPay(nil, nil,true)
    local moneyNum = RMBTb[zgCfg.rechargeCN].rmb
    if G_isZhCN() == false then
        moneyNum=G_getMoney_new(zgCfg.rechargeGER)
    end
    local btnStr = getlocal("ac_dybjj_lb1",{moneyNum,mType})

    if flag == 1 and rFlag == 0 then
        btnPic = "newUI_btn6.png"
        btnStr = getlocal("daily_scene_get")
        lbColor = G_ColorWhite
    elseif rFlag == 1 then
        btnStr = getlocal("activity_hadReward")
    end
    local funcBtn = G_addBtn(self.btnBg, self.layerNum, ccp(btnX, btnY), btnStr, btnPic, btnPic, btnHandler, {anchorCcp=ccp(0.5, 0.5), childNum=2, touchNum=4, lbTag=111})
    local btnLb = tolua.cast(funcBtn:getChildByTag(111),"CCLabelTTF")
    if btnLb then
        btnLb:setColor(lbColor)
        if not(flag == 1 and rFlag == 0) then
            btnLb:setPositionY(33)
        end
    end
    if flag == 0 then
        -- VIP点数
        local vipPic = G_addSp(funcBtn, ccp(funcBtn:getContentSize().width + 10, G_getH(funcBtn)/2), "vipPoint.png",{scale=0.5, anchorCcp=ccp(0, 0.5)})
        if G_isZhCN() == false then
            G_addLb(vipPic, ccp(G_getW(vipPic) + 10, G_getH(vipPic)/2), zgCfg.vipPointGem, 40)
        else
            G_addLb(vipPic, ccp(G_getW(vipPic) + 10, G_getH(vipPic)/2), zgCfg.vipPointCN, 40)
        end
    end

    if rFlag == 1 then
        funcBtn:setEnabled(false)
    end
end

function acYxzhqPriDialog:hideMainUI()
end

function acYxzhqPriDialog:dispose()
    G_rj("public/acYxzhq/ac_yxzhq_sdBg.png")
    G_rp("public/acYzrq/acYzrqImages")
    self.layerNum = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end
