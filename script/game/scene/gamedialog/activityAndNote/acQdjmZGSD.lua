acQdjmZGSD=newSmallDialog:new()

function acQdjmZGSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.bkg = "BlackBg.png"
    nc.bkgRect = CCRectMake(2,2,2,2)
    nc.dialogWidth = G_SW
    nc.dialogHeight = G_SH
	return nc
end

function acQdjmZGSD:initOtherParams(params)

end

function acQdjmZGSD:initContent()
    self.bgLayer:setOpacity(0)
    self.closeBtnItem:setVisible(false)
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    if self.titleBg then
        self.titleBg:setVisible(false)
    end

    local closeFunc = function()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        self:close()
    end
    local mask = G_addScale9Sp(self.bgLayer, ccp(0,0), "BlackAlphaBg.png",CCRect(10, 10, 1, 1), CCSizeMake(G_SW,G_SH), {touchNum = 4,callFun = closeFunc,opacity = 0,layerNum = self.layerNum, anchorCcp = ccp(0,0)})

    local mw,mh = 640,671
    self.cfg = acQdjmVoApi:getAcCfg()

    local bg = G_addSp_noPlist(self.bgLayer, "public/acQdjm/ac_qdjm_hyzys_bg.png", ccp(G_SW /2,G_SH- 192), {anchorCcp=ccp(0.5,1)})
    local tlb = G_addWrapLb(bg,ccp(320,560),getlocal("ac_qdjm_cz_title"),G_getLS(26,24),400, {fColor = ccc3(253,251,231),anchorCcp=ccp(0.5,0.5), lbType="center"})
    self.bg = bg

    local close = G_addSp(bg,ccp(565,562),"ac_qdjm_close.png", {anchorCcp=ccp(0.5,0.5), callFun = closeFunc, touchNum = 4, layerNum = self.layerNum})

    local cz = G_addSp(bg,ccp(81,472),"ac_qdjm_cz.png", {anchorCcp=ccp(0.5,0.5)})
    local tips1 = G_addWrapLb(cz,ccp(65,42),getlocal("ac_qdjm_cz_tips"),G_getLS(20,20),120, {isBold = true,anchorCcp=ccp(0.5,0.5), lbType="center"})
    tips1:setRotation(-15)

    local tf1 = G_addSp(bg,ccp(320,452),"ac_qdjm_zg_tfl.png", {anchorCcp=ccp(0.5,0.5)})
    local tf2 = G_addSp(bg,ccp(320,305),"ac_qdjm_zg_tfl.png", {anchorCcp=ccp(0.5,0.5)})

    local tips1 = G_addWrapLb(tf1,getCenterPoint(tf1),getlocal("ac_bzld_cz_tips1"),G_getLS(20,20),400, {fColor1 = ccc3(128,255,209),anchorCcp=ccp(0.5,0.5), lbType="center"})
    local tips2 = G_addWrapLb(tf2,getCenterPoint(tf2),getlocal("ac_bzld_cz_tips2"),G_getLS(20,20),400, {fColor1 = ccc3(255,249,184),anchorCcp=ccp(0.5,0.5), lbType="center"})
    
    local node1 = G_addNode(bg,ccp(94,349),{size = CCSizeMake(450,80), anchorCcp = ccp(0,0)})
    local node2 = G_addNode(bg,ccp(94,200),{size = CCSizeMake(450,80), anchorCcp = ccp(0,0)})

    local buyReward = acQdjmVoApi:getAcCfg("buyReward")
    local rd = FormatItem(buyReward,nil,true)
    local posTbx = G_getIconSequencePosx(2,98,G_getCx(node1),#rd)
    for k, v in pairs(rd) do
        local item = G_addItem(node1,self.layerNum +1,ccp(posTbx[k],G_getH(node1) / 2),80,v,{isShowNum = true,callFun = nil,anchorCcp = ccp(0.5,0.5)})
    end

    local rd2 = acQdjmVoApi:getDoubleRewardList()
    local posTbx2 = G_getIconSequencePosx(2,98,G_getCx(node2),#rd2)
    for k, v in pairs(rd2) do
        local item = G_addItem(node2,self.layerNum +1,ccp(posTbx2[k],G_getH(node2) / 2),80,v,{isShowNum = false,callFun = nil,anchorCcp = ccp(0.5,0.5)})
        local sign = G_addSp(node2,ccp(posTbx2[k] + 44,G_getH(node2) / 2 + 43),"ac_bzld_sign.png", {anchorCcp=ccp(1,1)})
    end

    local function buyFun()
        -- 礼包直购id，人民币数目，国外金币数
        local state = acQdjmVoApi:getRechargeState()
        if not state then
        -- 未购买，执行直购流程
            local rChargeCN = acQdjmVoApi:getAcCfg("rChargeCN")
            local rChargeGEM = acQdjmVoApi:getAcCfg("rChargeGEM")
            local parStr=(zgmatchCfg.qdjm  + rChargeCN - 1).."_1"

            if G_curPlatName()=="0" then
                ----- 直购测试接口 --------
                local function realSwitchSubTab(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true and sData.data.qdjm then
                        G_closeAllCommonDialog()
                        self:close()
                    end
                end
                socketHelper:qdjm_zgbuy(realSwitchSubTab)
                ----- 直购测试接口 --------
            else
                if G_isZhCN() == false then
                    parStr=(zgmatchCfg.qdjm + rChargeGEM - 1).."_1"
                    G_goZeroPay(rChargeGEM, parStr, self.layerNum)
                else
                    vipVoApi:gotoRecharge_forZeroPay(rChargeCN, parStr)
                end
                self:close()
                G_closeAllCommonDialog()
            end
        else
           
        end
    end
    local btn,xx,lb = G_addBtn(bg,self.layerNum,ccp(G_getW(bg)*0.5, 110),"","ac_qdjm_change_btn.png","ac_qdjm_change_btn.png",buyFun,{tag = 101,anchorCcp=ccp(0.5,0.5), touchNum=5})
    self.giftBtn = btn
    self.giftLb = lb
    self.giftLb:setPositionY(self.giftLb:getPositionY() + 10)
    self.giftLb:setColor(ccc3(0,0,0))
    self:refreshGiftBtn()
end

function acQdjmZGSD:refreshGiftBtn()
    local state = acQdjmVoApi:getRechargeState()
    local rChargeCN = acQdjmVoApi:getAcCfg("rChargeCN") or 0
    if G_isGermony() == true then
        rChargeCN = acQdjmVoApi:getAcCfg("rChargeGEM") or 0
    elseif G_isUS() == true then
        rChargeCN = acQdjmVoApi:getAcCfg("rChargeNA") or 0
    end
    local leftBuyStr=G_getMoneyName2(rChargeCN)
    if state then
        leftBuyStr = getlocal("hasBuy")
    end
    self.giftLb:setString(leftBuyStr)
    self.giftBtn:setEnabled(not state)
end

function acQdjmZGSD:dispose()
    G_rj("public/acQdjm/ac_qdjm_hyzys_bg.png")
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end




