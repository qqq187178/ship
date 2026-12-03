acJzzzLvRdDialog = smallDialog:new()

function acJzzzLvRdDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function acJzzzLvRdDialog:init(layerNum,callback)
    self.layerNum = layerNum
    self.isTouch = false
    self.isUseAmi = true
    self.callback=callback
    
    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setBSwallowsTouches(true);
    sceneGame:addChild(self.dialogLayer, layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    self.dialogLayer:setTouchPriority(-(layerNum - 1) * 20 - 1)

    local function closeFun()
        self:close()
    end
    local maskBkg=G_addSp(self.dialogLayer, ccp(G_SW*0.5, G_SH*0.5), "ac_jzzz_rdBkg.png", {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum+1, touchNum=2, callFun=closeFun})
    maskBkg:setScaleX(G_SW/G_getW(maskBkg))
    maskBkg:setScaleY(G_SH/G_getH(maskBkg))

    self.bgLayer=G_addSp(self.dialogLayer, ccp(G_SW*0.5, G_SH*0.5), "ac_jzzz_bkg3.png", {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum+1, touchNum=2, callFun=closeFun})
    local bkgW=G_getW(self.bgLayer)
    local bkgH=G_getH(self.bgLayer)
    --------------------------------------------------
    local vo=acJzzzVoApi:getAcVo()
    local cfg=vo.acCfg
    local moneyNum=G_getMoney_ac(cfg.needCharge)
    local payCfg=G_getPayCfg("platCfgStoreCfg")
    local mType=payCfg.moneyType[GetMoneyName()]
    local costStr=getlocal("ac_dybjj_lb1",{moneyNum,mType})

    local titleLb=G_addWrapLb(self.bgLayer, ccp(bkgW*0.5-80, bkgH-32), getlocal("ac_jzzz_lb9"), G_getLS(20,16), 160, {anchorCcp=ccp(0,0.5), lbType="center", fColor=ccc3(255,252,201)})

    local descBkg = G_addScale9Sp(self.bgLayer, ccp(bkgW*0.5, bkgH-80), "ac_jzzz_bkg2.png", CCRect(18,15,1,1), CCSizeMake(260,G_getLS(36,66)), {anchorCcp=ccp(0.5,1)} )
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
        G_addWrapLb(descBkg, ccp(3, G_getH(descBkg)*0.5), getlocal("ac_jzzz_lb13",{cfg.chargeGetNums}), G_getLS(22,18), G_getW(descBkg)-6, {anchorCcp=ccp(0,0.5), lbType="center"})
    else
        local lb1=G_addLb(descBkg, ccp(8, G_getH(descBkg)*0.5), getlocal("ac_jzzz_lb14"), 25, {fColor=ccc3(242,184,84), anchorCcp=ccp(0,0.5)})
        local sp1=acJzzzVoApi:getZheSp(descBkg, ccp(8+G_getW(lb1),G_getH(descBkg)*0.5-15), tostring(cfg.chargeGetNums))
        G_addLb(descBkg, ccp(8+G_getW(lb1)+55, G_getH(descBkg)*0.5), getlocal("ac_jzzz_lb15"), 25, {fColor=ccc3(242,184,84), anchorCcp=ccp(0,0.5)})
    end

    -- icon
    local posTb={ccp(172.5, 133.5),ccp(271.5, 133.5),ccp(370.5, 133.5),ccp(468.5, 133.5),ccp(567.5, 133.5)}
    for i=1,5 do
        local px2=posTb[i].x
        local py2=posTb[i].y
        local px1=px2-40
        local py1=py2+30
        local numSp=acJzzzVoApi:getZheSp(self.bgLayer, ccp(px1, py1), "-"..(cfg.chargeDiscount[i]*100).."%", true, 0.9)
        G_addSp(self.bgLayer, ccp(px2, py2), "ac_jzzz_b"..i..".png", {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum+1, touchNum=5, callFun=buyFun})
    end
    
    local function buyFun()
        print("buy...")
        self:close()
        local parStr=(zgmatchCfg.jzzz+cfg.needCharge-1)
        if G_curPlatName()=="0" then
            -- local function callback()
            -- end
            -- socketHelper:jzzz_zgTest(callback)
        else
            G_goZeroPay(cfg.needCharge,parStr,self.layerNum)
        end
    end
    local buyBtn=G_addSp(self.bgLayer, ccp(bkgW*0.5, -20), "ac_jzzz_btn1.png", {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum+1, touchNum=5, callFun=buyFun})
    local btnLb=G_addLb(buyBtn, ccp(G_getW(buyBtn)*0.5, G_getH(buyBtn)*0.7), costStr, 22, {fColor=ccc3(76,64,40), anchorCcp=ccp(0.5,0.5)})
    
    local desc2Lb=G_addWrapLb(self.bgLayer, ccp(bkgW*0.5, 56), getlocal("ac_jzzz_lb11"), G_getLS(20,16), 360, {fColor=ccc3(135,107,60), anchorCcp=ccp(0.5,0.5), lbType="center"})
    
    local pSp=G_addSp(self.bgLayer, ccp(bkgW*0.66, -10), "ac_jzzz_bkg1.png", {anchorCcp=ccp(0,0.5)})
    G_addLb(pSp, ccp(18, 52), getlocal("ac_jzzz_lb12"), G_getLS(18,16), {anchorCcp=ccp(0,1), fColor=ccc3(255,252,201)})
    acJzzzVoApi:getZheSp(pSp, ccp(16,5), (cfg.chargeRate*100).."%")
end
