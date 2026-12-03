-- 旋涡探宝 月卡直购小界面
relicMonthCardSD=newSmallDialog:new()

function relicMonthCardSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.closeBtnPic = "newUI_closeBtn3.png"

    return nc
end

function relicMonthCardSD:dispose()

end

function relicMonthCardSD:initOtherParams(params)
    
end

function relicMonthCardSD:initContent()
    
    self.bgLayer:setOpacity(0)
    self.bgLayer:setPositionY(G_VisibleSizeHeight/2+55)
    self.blackTouchCloseBg:setOpacity(255)
    self.closeBtnItem:setPosition(self.dialogWidth-30,self.dialogHeight-22)

    local bgSp = G_addSp_noPlist(self.bgLayer, "public/relic/relic_bkg_4.png", ccp(self.dialogWidth/2,self.dialogHeight/2), {anchorCcp=ccp(0.5,0.5), childNum=1})

    G_addWrapLb(self.bgLayer, ccp(self.dialogWidth/2, self.dialogHeight-65), getlocal("relic_month_cardTitle"), G_getLS(28,22), 400,{anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center",childNum=2,isBold=true})

    G_addWrapLb(self.bgLayer, ccp(320, self.dialogHeight-415), getlocal("relic_month_cardWord1"), G_getLS(36,20), 200,{anchorCcp=ccp(1,0.5),lbType="right",lbTypeV="center",childNum=2, fColor=ccc3(215,255,254)})

    G_addWrapLb(self.bgLayer, ccp(340, self.dialogHeight-425), getlocal("relic_month_cardWord2"), G_getLS(36,20), 200,{anchorCcp=ccp(0,0.5),lbType="left",lbTypeV="center",childNum=2, fColor=ccc3(215,255,254)})

    local rwdBgSp = G_addSp(self.bgLayer, ccp(self.dialogWidth/2,self.dialogHeight-500), "relic_month_titleBg1.png", {noTouch=true, anchorCcp=ccp(0.5,0), childNum=1})

    G_addWrapLb(rwdBgSp, ccp(G_getW(rwdBgSp)/2, G_getH(rwdBgSp)/2), getlocal("relic_month_cardRwdTitle1"), G_getLS(20,16), 290,{anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center",childNum=1,fColor=ccc3(183,247,255)})

    local getBgSp1 = G_addSp(self.bgLayer, ccp(self.dialogWidth/2-2,G_getPy(rwdBgSp)-10), "relic_month_labelBg.png", {noTouch=true, anchorCcp=ccp(1,1), childNum=1})

    local buyGetItem = FormatItem(relicVoApi:getCfg("bReward"), nil, true)[1]
    local gemsSp = G_addItem(getBgSp1, self.layerNum, ccp(35,G_getH(getBgSp1)/2), 40, buyGetItem, {anchorCcp=ccp(0.5,0.5),touchNum=6,isShowNum=false, isNoBg=true})

    G_addLb(getBgSp1, ccp(G_getPx(gemsSp)+20+5, G_getPy(gemsSp)), buyGetItem.num, G_getLS(20,16), {anchorCcp=ccp(0,0.5),childNum=1,fColor=ccc3(183,247,255)})

    local getBgSp2 = G_addSp(self.bgLayer, ccp(self.dialogWidth/2+2,G_getPy(getBgSp1)), "relic_month_labelBg.png", {noTouch=true, anchorCcp=ccp(0,1), childNum=1})

    G_addWrapLb(getBgSp2, ccp(G_getW(getBgSp2)-30, G_getH(getBgSp2)/2), getlocal("relic_month_cardBuff"), G_getLS(18,16), 195, {anchorCcp=ccp(1,0.5),lbType="right",lbTypeV="center",childNum=1})

    G_addLb(getBgSp2, ccp(G_getW(getBgSp2)-30, G_getH(getBgSp2)/2), "+"..relicVoApi:getCfg("bLimit"), G_getLS(20,16), {anchorCcp=ccp(0,0.5),childNum=1,fColor=G_ColorEquipGreen})

    local rwdBgSp2 = G_addSp(self.bgLayer, ccp(G_getPx(rwdBgSp),G_getPy(rwdBgSp)-75), "relic_month_titleBg2.png", {noTouch=true, anchorCcp=ccp(0.5,0), childNum=1})

    G_addWrapLb(rwdBgSp2, ccp(G_getW(rwdBgSp2)/2, G_getH(rwdBgSp2)/2), getlocal("relic_month_cardRwdTitle2"), G_getLS(20,16), 290,{anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center",childNum=1,fColor=ccc3(255,249,184)})

    local dailyRwdTb = FormatItem(relicVoApi:getCfg("dReward"), nil, true)
    local posXTb = G_getIconSequencePosx(2,95,self.dialogWidth/2,#dailyRwdTb)
    for k, v in pairs(dailyRwdTb) do
        G_addItem(self.bgLayer, self.layerNum, ccp(posXTb[k],G_getPy(rwdBgSp2)-45), 70, v, {anchorCcp=ccp(0.5,0.5),touchNum=6,isShowNum=true})
    end

    local isUS = (kingBattleVoApi:getPlatId() == "ship_us")
    local giftId = G_isGermony() == true and 2 or 1
    if isUS == true then
        giftId = 3
    end
    local prictTb = {relicVoApi:getCfg("rChargeCN"),relicVoApi:getCfg("rChargeGEM"),relicVoApi:getCfg("rChargeNA")}
    local vipPointTb = {relicVoApi:getCfg("vipPointCN"),relicVoApi:getCfg("vipPointGEM"),relicVoApi:getCfg("vipPointNA")}
    local price = prictTb[giftId]

    local function clickHandler(tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        self:close()
        G_closeAllCommonDialog()
        
        local product_name = (zgmatchCfg.relic+price-1).."_"..giftId
        if G_curPlatName() == "0" then
            
        else
            G_gotoPay(price,product_name,3)
        end
    end

    local moneyNum,mType = G_getMoneyName(price)
    if isUS == true then
        moneyNum = G_getMoneyName(price)
    end
    local btnItem, btnMenu, btnLb = G_addBtn(self.bgLayer, self.layerNum, ccp(self.dialogWidth/2,-85), getlocal("ac_dybjj_lb1",{moneyNum,mType}), "newUI_btn18.png","newUI_btn18.png", clickHandler, {useBtn6=true, anchorCcp=ccp(0.5,0.5), childNum=10, touchNum=8})
    btnLb:setColor(ccc3(74,41,0))

    local vipSp=G_addSp(btnItem, ccp(G_getW(btnItem)/2, G_getH(btnItem)+22), "vipPoint.png" , {anchorCcp=ccp(1,0.5), scale=0.4})
    G_addLb(btnItem, ccp(G_getPx(vipSp)+2, G_getPy(vipSp)), vipPointTb[giftId], 20, {anchorCcp=ccp(0,0.5), isBold=true})
end



