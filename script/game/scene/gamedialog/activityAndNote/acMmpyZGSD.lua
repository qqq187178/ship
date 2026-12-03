acMmpyZGSD=newSmallDialog:new()

function acMmpyZGSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.bkg = "BlackBg.png"
    nc.bkgRect = CCRectMake(2,2,2,2)
    nc.dialogWidth = G_SW
    nc.dialogHeight = G_SH
	return nc
end

function acMmpyZGSD:initOtherParams(params)

end

function acMmpyZGSD:initContent()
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

    local mw,mh = 640,476
    self.cfg = acMmpyVoApi:getAcCfg()

    local bg = G_addSp_noPlist(self.bgLayer, "public/acMmpy/ac_mmpy_cz_bg.png", ccp(G_SW /2,G_SH*0.5), {anchorCcp=ccp(0.5,0.5)})
    local tlb = G_addWrapLb(bg,ccp(227,mh - 86),getlocal("ac_mmpy_cz_title"),G_getLS(40,25),300, {fColor = ccc3(253,251,231),anchorCcp=ccp(0.5,0.5), lbType="center"})
    self.bg = bg

    local pValue = acMmpyVoApi:getAcCfg("pValue")
    local tips = G_addWrapLb(bg,ccp(58,mh - 187),getlocal("ac_mmpy_cz_tips",{pValue}),G_getLS(20,20),400, {fColor = ccc3(79,57,19),anchorCcp=ccp(0,0.5), lbType="left"})
   
    local pReward = acMmpyVoApi:getAcCfg("pReward")
    local prd = FormatItem(pReward,nil,true)[1]
    local pIcon = G_addItem(bg, self.layerNum, ccp(177,mh - 277), 100, prd, {anchorCcp=ccp(0,1),touchNum=6,isShowNum=true, childNum=2})

    local function buyFun()
        local vo = acMmpyVoApi:getAcVo()
        local zgm = self.cfg.zg
        local state = acMmpyVoApi:getRechargeState()
        if state == 1 then
            local payIdx = G_getPayIdxByCfg(vo.acCfg.zg)
            local parStr=(zgmatchCfg.mmpy+payIdx-1)
            if G_curPlatName()=="0" then
                ------- 直购测试接口 --------
                local function callBack(fn,data)
                    local ret,sData=base:checkServerData(data)
                    self:close()
                    G_closeAllCommonDialog()
                end
                socketHelper:acPay_test("mmpy", parStr, callBack)
                ----- 直购测试接口 --------
            else
                G_gotoPay(payIdx,parStr,self.layerNum)
                self:close()
                G_closeAllCommonDialog()
            end
        elseif state == 2 then
            acMmpyVoApi:getGift(function()
                self:refreshGiftBtn()
                if self.parent and self.parent.refreshProNum then
                    self.parent:refreshProNum()
                    self.parent:refreshBtnState()
                end
            end)
        end
    end
    local btn,xx,lb = G_addBtn(bg,self.layerNum,ccp(G_getW(bg)*0.5, -22),"","ac_mmpy_cz_btn.png","ac_mmpy_cz_btn.png",buyFun,{tag = 101,anchorCcp=ccp(0.5,1), touchNum=5})
    lb:setColor(ccc3(74,38,0))
    self.giftBtn = btn
    self.giftLb = lb
    self.giftLb:setPositionY(self.giftLb:getPositionY() + 3)
    self:refreshGiftBtn()
end

function acMmpyZGSD:refreshGiftBtn()
    local vo=acMmpyVoApi:getAcVo()
    local state = acMmpyVoApi:getRechargeState()
    local payIdx = G_getPayIdxByCfg(vo.acCfg.zg)
    local leftBuyStr=G_getMoneyName2(payIdx)
    if state == 2 then
        leftBuyStr = getlocal("daily_scene_get")
    elseif state == 3 then
        leftBuyStr = getlocal("activity_hadReward")
    end
    self.giftLb:setString(leftBuyStr)
    self.giftBtn:setEnabled(state ~= 3)
end

function acMmpyZGSD:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end




