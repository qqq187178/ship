acBzldZGSD=newSmallDialog:new()

function acBzldZGSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.bkg = "BlackBg.png"
    nc.bkgRect = CCRectMake(2,2,2,2)
    nc.dialogWidth = G_SW
    nc.dialogHeight = G_SH
	return nc
end

function acBzldZGSD:initOtherParams(params)

end

function acBzldZGSD:initContent()
    self.bgLayer:setOpacity(0)
    self.closeBtnItem:setVisible(false)
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    if self.titleBg then
        self.titleBg:setVisible(false)
    end

    local closeFunc = function()
        self:close()
    end
    local mask = G_addScale9Sp(self.bgLayer, ccp(0,0), "BlackAlphaBg.png",CCRect(10, 10, 1, 1), CCSizeMake(G_SW,G_SH), {touchNum = 4,callFun = closeFunc,opacity = 0,layerNum = self.layerNum, anchorCcp = ccp(0,0)})

    local mw,mh = 640,671
    self.cfg = acBzldVoApi:getAcCfg()

    local bg = G_addSp_noPlist(self.bgLayer, "public/acBzld/ac_bzld_hyzys_bg.png", ccp(G_SW /2,G_SH*0.5  + 40), {anchorCcp=ccp(0.5,0.5)})
    local tlb = G_addWrapLb(bg,ccp(247,497),getlocal("ac_bzld_cz_title"),G_getLS(36,30),400, {fColor = ccc3(253,251,231),anchorCcp=ccp(0.5,0.5), lbType="center"})
    self.bg = bg

    G_addSp(bg,ccp(498,516),"ac_bzld_zk.png", {anchorCcp=ccp(0.5,0.5)})

    local tips1 = G_addWrapLb(bg,ccp(320,418),getlocal("ac_bzld_cz_tips1"),G_getLS(20,20),400, {fColor = ccc3(128,255,209),anchorCcp=ccp(0.5,0.5), lbType="center"})
    local tips2 = G_addWrapLb(bg,ccp(320,280),getlocal("ac_bzld_cz_tips2"),G_getLS(20,20),400, {fColor = ccc3(255,249,184),anchorCcp=ccp(0.5,0.5), lbType="center"})
    
    local node1 = G_addNode(bg,ccp(94,310),{size = CCSizeMake(450,80), anchorCcp = ccp(0,0)})
    local node2 = G_addNode(bg,ccp(94,170),{size = CCSizeMake(450,80), anchorCcp = ccp(0,0)})

    local buyReward = acBzldVoApi:getAcCfg("buyReward")
    local rd = FormatItem(buyReward,nil,true)
    local posTbx = G_getIconSequencePosx(2,98,G_getCx(node1),#rd)
    for k, v in pairs(rd) do
        local item = G_addItem(node1,self.layerNum +1,ccp(posTbx[k],G_getH(node1) / 2),80,v,{isShowNum = true,callFun = nil,anchorCcp = ccp(0.5,0.5)})
    end

    local rd2 = acBzldVoApi:getDoubleRewardList()
    local posTbx2 = G_getIconSequencePosx(2,98,G_getCx(node2),#rd2)
    for k, v in pairs(rd2) do
        local item = G_addItem(node2,self.layerNum +1,ccp(posTbx2[k],G_getH(node2) / 2),80,v,{isShowNum = false,callFun = nil,anchorCcp = ccp(0.5,0.5)})
        local sign = G_addSp(node2,ccp(posTbx2[k] + 44,G_getH(node2) / 2 + 43),"ac_bzld_sign.png", {anchorCcp=ccp(1,1)})
    end

    local function buyFun()
        -- 礼包直购id，人民币数目，国外金币数
        local state = acBzldVoApi:getRechargeState()
        if not state then
        -- 未购买，执行直购流程
            local rChargeCN = acBzldVoApi:getAcCfg("rChargeCN")
            local rChargeGEM = acBzldVoApi:getAcCfg("rChargeGEM")
            local parStr=(zgmatchCfg.bzld  + rChargeCN - 1).."_1"

            if G_curPlatName()=="0" then
                ----- 直购测试接口 --------
                local function realSwitchSubTab(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true and sData.data.bzld then
                        G_closeAllCommonDialog()
                    end
                end
                socketHelper:bzld_zgbuy(realSwitchSubTab)
                ----- 直购测试接口 --------
            else
                if G_isZhCN() == false then
                    parStr=(zgmatchCfg.bzld + rChargeGEM - 1).."_1"
                    G_goZeroPay(rChargeGEM, parStr, self.layerNum)
                else
                    vipVoApi:gotoRecharge_forZeroPay(rChargeCN, parStr)
                end
                G_closeAllCommonDialog()
            end
        else
           
        end
    end
    local btn,xx,lb = G_addBtn(bg,self.layerNum,ccp(G_getW(bg)*0.5, 45),"","ac_bzld_zg_btn1.png","ac_bzld_zg_btn1.png",buyFun,{tag = 101,anchorCcp=ccp(0.5,1), touchNum=5})
    self.giftBtn = btn
    self.giftLb = lb
    self:refreshGiftBtn()
end

function acBzldZGSD:refreshGiftBtn()
    local state = acBzldVoApi:getRechargeState()
    local rChargeCN = acBzldVoApi:getAcCfg("rChargeCN") or 0
    if G_isGermony() == true then
        rChargeCN = acBzldVoApi:getAcCfg("rChargeGEM") or 0
    elseif G_isUS() == true then
        rChargeCN = acBzldVoApi:getAcCfg("rChargeNA") or 0
    end
    local leftBuyStr=G_getMoneyName2(rChargeCN)
    if state then
        leftBuyStr = getlocal("hasBuy")
    end
    self.giftLb:setString(leftBuyStr)
    self.giftBtn:setEnabled(not state)
end

function acBzldZGSD:dispose()
    G_rj("public/acBzld/ac_bzld_hyzys_bg.png")
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end




