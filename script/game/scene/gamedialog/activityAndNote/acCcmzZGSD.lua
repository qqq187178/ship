acCcmzZGSD=newSmallDialog:new()

function acCcmzZGSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.bkg = "BlackBg.png"
    nc.bkgRect = CCRectMake(2,2,2,2)
    nc.dialogWidth = G_SW
    nc.dialogHeight = G_SH
    nc.bgPic = nil
	return nc
end

function acCcmzZGSD:initOtherParams(params)

end

function acCcmzZGSD:addRewardNode(node, rewardTb, isShowNum, showSign)
    if node == nil then
        return
    end
    local rtb = rewardTb or {}
    if SizeOfTable(rtb) <= 0 then
        return
    end
    local posTbx = G_getIconSequencePosx(2, 98, G_getCx(node), #rtb)
    for k, itemData in pairs(rtb) do
        G_addItem(node, self.layerNum + 1, ccp(posTbx[k], G_getH(node) / 2), 80, itemData, {isShowNum = isShowNum == true, callFun = nil, anchorCcp = ccp(0.5,0.5)})
        if showSign == true then
            G_addSp(node, ccp(posTbx[k] + 44, G_getH(node) / 2 + 43), "ac_bzld_sign.png", {anchorCcp = ccp(1,1)})
        end
    end
end

function acCcmzZGSD:initContent()
    self.blackAlphaOpacity = 210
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
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        self:close()
    end
    local mask = G_addScale9Sp(self.bgLayer, ccp(0,0), "BlackAlphaBg.png",CCRect(10, 10, 1, 1), CCSizeMake(G_SW,G_SH), {touchNum = 4,callFun = closeFunc,opacity = 0,layerNum = self.layerNum, anchorCcp = ccp(0,0)})

    self.cfg = acCcmzVoApi:getAcCfg() or {}
    local supplyRewardTb = acCcmzVoApi:getSupplyRewardList() or {}
    local hasSupplyReward = SizeOfTable(supplyRewardTb) > 0 and acCcmzVoApi:isupply() ~= true
    local bgPic = hasSupplyReward and "public/acCcmz/ac_ccmz_yl_zg_bg2.png" or "public/acCcmz/ac_ccmz_yl_zg_bg1.png"
    self.bgPic = bgPic

    local bg = G_addSp_noPlist(self.bgLayer, bgPic, ccp(G_SW /2,G_SH - 128), {anchorCcp=ccp(0.5,1)})
    local mH = G_getH(bg)
    G_addWrapLb(bg,ccp(391,mH - 87),getlocal("ac_ccmz_cz_title"),G_getLS(36,30),400, {fColor = ccc3(253,251,231),anchorCcp=ccp(0.5,0.5), lbType="center"})
    self.bg = bg

    G_addSp(bg,ccp(516,mH - 267),"ac_bzld_zk.png", {anchorCcp=ccp(0.5,0.5)})

    local tip1Bg = G_addSp(bg, ccp(320, mH - 311), "ac_ccmz_gmld.png", {anchorCcp = ccp(0.5, 0.5)})
    local tip2Bg = G_addSp(bg, ccp(320, mH - 448), "ac_ccmz_jlfb.png", {anchorCcp = ccp(0.5, 0.5)})
    local tip3Bg = G_addSp(bg, ccp(320, mH - 588), "ac_ccmz_jlfb.png", {anchorCcp = ccp(0.5, 0.5)})

    G_addWrapLb(tip1Bg, ccp(G_getW(tip1Bg) * 0.5, G_getH(tip1Bg) * 0.5), getlocal("ac_ccmz_cz_tips1"), G_getLS(20,20), 400, {fColor = ccc3(204,255,255),anchorCcp=ccp(0.5,0.5), lbType="center"})
    G_addWrapLb(tip2Bg, ccp(G_getW(tip2Bg) * 0.5, G_getH(tip2Bg) * 0.5), getlocal("ac_bzld_cz_tips2"), G_getLS(20,20), 400, {fColor = ccc3(255,255,204),anchorCcp=ccp(0.5,0.5), lbType="center"})
    local tips3 = G_addWrapLb(tip3Bg, ccp(G_getW(tip3Bg) * 0.5, G_getH(tip3Bg) * 0.5), getlocal("ac_ccmz_cz_tips3"), G_getLS(20,20), 400, {fColor = ccc3(255,255,204),anchorCcp=ccp(0.5,0.5), lbType="center"})
    local infoPosX = G_getW(tip3Bg) * 0.5
    local function tips3InfoFunc()
        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        local tipPosX = tip3Bg:getPositionX() - G_getW(tip3Bg) * 0.5 + infoPosX
        local tipPosY = tip3Bg:getPositionY() + 32
        G_addSmallTips(bg, ccp(tipPosX, tipPosY), getlocal("ac_ccmz_tips_lab1"), self.layerNum + 1)
    end
    local tips3InfoSp = G_addSp(tip3Bg, ccp(G_getW(tip3Bg) * 0.5, G_getH(tip3Bg) * 0.5), "ac_ccmz_jl_info.png", {anchorCcp = ccp(0.5,0.5), layerNum = self.layerNum, touchNum = 6, callFun = tips3InfoFunc})
    infoPosX = G_getW(tip3Bg) * 0.5 + G_getW(tips3, true) * 0.5 + G_getW(tips3InfoSp, true) * 0.5 + 6
    local maxInfoX = G_getW(tip3Bg) - G_getW(tips3InfoSp, true) * 0.5 - 6
    if infoPosX > maxInfoX then
        infoPosX = maxInfoX
    end
    tips3InfoSp:setPosition(ccp(infoPosX, G_getH(tip3Bg) * 0.5))
    
    local node1 = G_addNode(bg,ccp(94, mH - 419),{size = CCSizeMake(450,80), anchorCcp = ccp(0,0)})
    local node2 = G_addNode(bg,ccp(94,mH - 560),{size = CCSizeMake(450,80), anchorCcp = ccp(0,0)})
    local node3 = G_addNode(bg,ccp(94,mH - 698),{size = CCSizeMake(450,80), anchorCcp = ccp(0,0)})

    local bpAdvRewardTb = acCcmzVoApi:getBpAdvancedRewardList() or {}
    self:addRewardNode(node1, bpAdvRewardTb, true, false)

    local taskDoubleRewardTb = acCcmzVoApi:getDoubleRewardList() or {}
    self:addRewardNode(node2, taskDoubleRewardTb, false, true)
    self:addRewardNode(node3, supplyRewardTb, true, false)

    tip3Bg:setVisible(hasSupplyReward)
    node3:setVisible(hasSupplyReward)

    local function buyFun()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        local state = acCcmzVoApi:getRechargeState()
        if not state then
            local rechargeCN = tonumber(acCcmzVoApi:getAcCfg("rechargeCN") or 0) or 0
            local rechargeGEM = tonumber(acCcmzVoApi:getAcCfg("rechargeGEM") or 0) or 0
            local rechargeNA = tonumber(acCcmzVoApi:getAcCfg("rechargeNA") or 0) or 0
            local matchCfgNum = (zgmatchCfg and zgmatchCfg.ccmz) or 0
            local parStr = ""

            if G_curPlatName()=="0" then
                -- local function realSwitchSubTab(fn,data)
                --     local ret,sData=base:checkServerData(data)
                --     if ret==true and sData.data and sData.data.ccmz then
                --         acCcmzVoApi:updateData(sData.data.ccmz)
                --         if sData.data.reward then
                --             FormatItem2(sData.data.reward, true, true)
                --         elseif sData.data.ccmz and sData.data.ccmz.reward then
                --             FormatItem2(sData.data.ccmz.reward, true, true)
                --         end
                --         if self.dataTb and self.dataTb.callback then
                --             self.dataTb.callback()
                --         end
                --         G_closeAllCommonDialog()
                --     end
                -- end
                -- socketHelper:ccmz_reward(realSwitchSubTab)
            else
                if matchCfgNum > 0 then
                    local payNum = rechargeCN
                    if G_isZhCN() == false then
                        payNum = rechargeGEM
                        if G_isUS() == true then
                            payNum = rechargeNA
                        end
                    end
                    parStr=(matchCfgNum + payNum - 1).."_1"
                end
                if G_isZhCN() == false then
                    local overseaPayNum = rechargeGEM
                    if G_isUS() == true then
                        overseaPayNum = rechargeNA
                    end
                    G_goZeroPay(overseaPayNum, parStr, self.layerNum)
                else
                    vipVoApi:gotoRecharge_forZeroPay(rechargeCN, parStr)
                end
                self:close()
                G_closeAllCommonDialog()
            end
        end
    end
    local btn,xx,lb = G_addBtn(bg,self.layerNum,ccp(G_getW(bg)*0.5,-35),"","ac_bzld_zg_btn1.png","ac_bzld_zg_btn1.png",buyFun,{tag = 101,anchorCcp=ccp(0.5,1), touchNum=5})
    self.giftBtn = btn
    self.giftLb = lb
    self:refreshGiftBtn()
end

function acCcmzZGSD:refreshGiftBtn()
    local state = acCcmzVoApi:getRechargeState()
    local rechargeCN = acCcmzVoApi:getAcCfg("rechargeCN") or 0
    if G_isGermony() == true then
        rechargeCN = acCcmzVoApi:getAcCfg("rechargeGEM") or 0
    elseif G_isUS() == true then
        rechargeCN = acCcmzVoApi:getAcCfg("rechargeNA") or 0
    end
    local leftBuyStr=G_getMoneyName2(rechargeCN)
    if state then
        leftBuyStr = getlocal("hasBuy")
    end
    self.giftLb:setString(leftBuyStr)
    self.giftBtn:setEnabled(not state)
end

function acCcmzZGSD:dispose()
    if self.bgPic then
        G_rj(self.bgPic)
        self.bgPic = nil
    end
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
