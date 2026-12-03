
-- 仿生聚能炉 抽奖奖励展示
acFsjnlLotteryRwdSD=newSmallDialog:new()

function acFsjnlLotteryRwdSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/seaDrillWar/seaDrillWar")
    G_ap("boatImage/newUI2/newUI_iconFlicker")
    return nc
end

function acFsjnlLotteryRwdSD:dispose()
    G_rp("public/seaDrillWar/seaDrillWar")
    G_rp("boatImage/newUI2/newUI_iconFlicker")
end

function acFsjnlLotteryRwdSD:initOtherParams(params)
    if params.clintres then
        self.clintres = params.clintres
    end
end

function acFsjnlLotteryRwdSD:initContent()

    if self.contentBg then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end

    if G_isNull(self.closeBtn) == false then
        self.closeBtn:removeFromParentAndCleanup(true)
        self.closeBtn = nil
    end

    G_addWrapLb(self.bgLayer, ccp(self.dialogWidth/2,self.dialogHeight-30), getlocal("acFsjnl_percent"), G_getLS(22,16), 200, {anchorCcp=ccp(0.5,0.5), childNum=3, lbType="center", lbTypeV="center", isBold=true})
    
    local addSp = G_addSp(self.bgLayer,ccp(205,self.dialogHeight-145),"seaDrillWar_rateAdd.png",{noTouch=true, anchorCcp=ccp(0,0.5),scale=1.5})
    local addPercent = self.clintres[3] or 0
    local rateStr = tostring(addPercent)
    local posX = G_getPx(addSp) + G_getW(addSp) + 5
    for i = 1, #rateStr, 1 do
        local numSp = "seaDrillWar_rateNum" .. string.sub(rateStr, i, i) .. ".png"
        local sp = G_addSp(self.bgLayer, ccp(posX, G_getPy(addSp)), numSp, {noTouch=true, anchorCcp = ccp(0, 0.5)})
        posX = G_getPx(sp) + G_getW(sp)
    end
    G_addSp(self.bgLayer, ccp(posX, G_getPy(addSp)), "seaDrillWar_ratePercent.png", {noTouch=true, anchorCcp = ccp(0, 0.5)})

    G_addWrapLb(self.bgLayer, ccp(self.dialogWidth/2,self.dialogHeight-275), getlocal("activity_wheelFortune4_reward"), G_getLS(22,16), 200, {anchorCcp=ccp(0.5,0.5), childNum=3, lbType="center", lbTypeV="center", isBold=true})

    local posXTb = G_getIconSequencePosx(1, 105, 70, 5)
    for k, v in pairs(self.clintres[2]) do
        local item = FormatItem(v,nil,true)[1]
        local iconW = 80
        local iconSp = G_addItem(self.bgLayer, self.layerNum, ccp(posXTb[(k-1)%5+1],self.dialogHeight-330-110*math.floor((k-1)/5)), iconW, item, {callFun=checkTvScroll,anchorCcp=ccp(0,1),touchNum=5,isShowNum=true})

        if self.clintres[4] then
            for kk, vv in pairs(self.clintres[4]) do
                if vv == k then
                    G_addRectFlicker3(self.bgLayer,5,iconW,iconW,ccp(G_getPx(iconSp)+iconW/2,G_getPy(iconSp)-iconW/2),5)       
                end 
            end
        end
    end

    self.blackTouchCloseBg:setTouchPriority(- (self.layerNum - 1) * 20 - 3)
end


