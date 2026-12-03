acHhjjDialog_v2=commonDialog:new()

function acHhjjDialog_v2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    self.curTabIdx=1
    self.tabTb={}
    self.redTb={}
    G_ap("public/achhjj")
    G_ap("public/achhjj_v2")
    G_ap("public/aczglb")
    G_ap("public/acpfzm")
    return nc
end 

function acHhjjDialog_v2:initTableView()
    local function realSwitchSubTab(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.hhjj then
            acHhjjVoApi:updateData(sData.data.hhjj)
            
            self:initTitle()
            self:updateUI()
        end
    end
    socketHelper:hhjj_refresh(realSwitchSubTab)
end

function acHhjjDialog_v2:initTitle()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    local bkg = G_addSp_noPlist(self.bgLayer, "public/acHhjjBkg_v2.jpg", ccp(G_SW*0.5, G_SH-80), {anchorCcp=ccp(0.5,1), childNum=1})
    local bkgW=G_getW(bkg)
    local bkgH=G_getH(bkg)

    local vo=acHhjjVoApi:getAcVo()
    local cfg=vo.acCfg

    local topBkg=G_addScale9Sp(self.bgLayer, ccp(G_SW*0.5, G_SH-80), "acHhjj_kuang3.png", CCRect(15,23,1,1), CCSizeMake(G_SW-10, 68), {anchorCcp=ccp(0.5,1), childNum=2} )
    local lbx=G_getLS(G_SW*0.5, 10)
    local ax=G_getLS(0.5, 0)
    local midTime=vo.st+24*3600*vo.acCfg.unlockLimitDays
    local timeStr1=getlocal("activity_time",{G_getDataTimeStr(vo.st), G_getDataTimeStr(midTime-1)})
    local lb1=G_addLb(topBkg, ccp(lbx, G_getH(topBkg)-5), getlocal("ac_hhjj_lb5",{timeStr1}), G_getLS(22,16), {anchorCcp=ccp(ax,1)})
    local timeStr2=getlocal("activity_time",{G_getDataTimeStr(midTime), G_getDataTimeStr(vo.et)})
    local lb2=G_addLb(topBkg, ccp(lbx, 5), getlocal("ac_hhjj_lb6",{timeStr2}), G_getLS(22,16), {anchorCcp=ccp(ax,0)})

    local topDescBkg=G_addSp(self.bgLayer, ccp(20, G_SH-155), "acHhjj_bannerTxtBg.png", {anchorCcp=ccp(0, 1), childNum=2} )
    local descLb1=G_addLb(topDescBkg, ccp(20, G_getH(topDescBkg)), getlocal("ac_hhjj_lb17_v2"), G_getLS(22,16), {anchorCcp=ccp(0,1), fColor=G_ColorYellow})
    local descLb2=G_addLb(topDescBkg, ccp(25, 0), getlocal("ac_hhjj_lb18_v2"), G_getLS(22,16), {anchorCcp=ccp(0,0), fColor=G_ColorYellow})
    -- 返利值
    local num = cfg.totalRate * 100
	local valueSpY = topDescBkg:getPositionY() - topDescBkg:getContentSize().height

	local spPic="ac_zglb_yellow"
	local sx=topDescBkg:getPositionX() + 50
	local len = string.len(num)
	for i=1,len do
		local picStr=spPic..string.sub(num, i, i)..".png"
		local sp2=G_addSp(self.bgLayer, ccp(sx,valueSpY), picStr, {anchorCcp=ccp(0,1)})
		sx = sp2:getPositionX()+sp2:getContentSize().width
    end
    G_addSp(self.bgLayer, ccp(sx,valueSpY), spPic.."11.png", {anchorCcp=ccp(0,1)})

    local function nilFunc()
    end

    local bottomBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc)
    bottomBg:setTouchPriority(-(self.layerNum-1)*20-6)
    local rect=CCSizeMake(640,110)
    bottomBg:setContentSize(rect)
    bottomBg:setOpacity(0)
    bottomBg:setAnchorPoint(ccp(0,1))
    bottomBg:setPosition(ccp(0,110))
    self.bgLayer:addChild(bottomBg, 6)

    self:refreshPro()
    self:refreshBtn()

    G_addInfoBtn(topBkg, self.layerNum+1, ccp(G_SW-36, G_getH(topBkg)*0.5), 7, "ac_hhjj_info")

    local function clkTabFun(a,b,tag)
        if tag==self.curTabIdx then
            do return end
        end
        self.tabTb[self.curTabIdx][1]:setOpacity(0)
        self.tabTb[self.curTabIdx][2]:setOpacity(255)
        if self.tabTb[self.curTabIdx][4] ~= nil then
            self.tabTb[self.curTabIdx][4]:setScaleX(self.tabTb[self.curTabIdx][2]:getContentSize().width/self.tabTb[self.curTabIdx][4]:getContentSize().width)
            self.tabTb[self.curTabIdx][4]:setScaleY(self.tabTb[self.curTabIdx][2]:getContentSize().height/self.tabTb[self.curTabIdx][4]:getContentSize().height)
        end
        self.curTabIdx=tag
        self.tabTb[self.curTabIdx][1]:setOpacity(255)
        self.tabTb[self.curTabIdx][2]:setOpacity(0)
        if self.tabTb[self.curTabIdx][4] ~= nil then
            self.tabTb[self.curTabIdx][4]:setScale(1)
        end
        if self.descLb3 then
            self.descLb3:setString(getlocal("ac_hhjj_lb19_v2",{cfg.activeDays, cfg.gemsCost[self.curTabIdx], cfg.propsWorth[self.curTabIdx]}))
        end

        self:updateUI()
    end

    local colorTb={ccc3(202,214,117), ccc3(188,235,233), ccc3(233,167,222), ccc3(238,177,67)}
    local sy=G_SH-80-bkgH+20
    local btnW=145
    local descLbHeight = 0
    for i=1,4 do
        local opacity1=self.curTabIdx==i and 255 or 0
        local opacity2=self.curTabIdx==i and 0 or 255
        local btnX=15+(i-1)*(btnW+10)+btnW*0.5
        local picStr1 = "acHhjj_tab"..i.."2.png"
        local picStr2 = "acHhjj_tab"..i..".png"

        local btn1=G_addSp(self.bgLayer, ccp(btnX,sy+40), picStr1, {layerNum=self.layerNum+1, touchNum=6, callFun=clkTabFun, anchorCcp=ccp(0.5,0.5), opacity=opacity1, tag=i})
        local btn2=G_addSp(self.bgLayer, ccp(btnX,sy+40), picStr2, {layerNum=self.layerNum+1, touchNum=6, callFun=clkTabFun, anchorCcp=ccp(0.5,0.5), opacity=opacity2, tag=i})
        local redSp=G_addSp(self.bgLayer, ccp(btnX+btnW*0.5, sy+50), "IconTip.png", {anchorCcp=ccp(1,0)})
        
        local maskSp
        if vo.gems<vo.acCfg.gemsRecharge[i] then
            maskSp=G_addSp(self.bgLayer, ccp(btnX, sy+40), "acHhjj_btnMask.png", {anchorCcp=ccp(0.5,0.5)}) -- 没解锁的时候按钮上的蒙版
            G_addSp(maskSp, ccp(maskSp:getContentSize().width/2, maskSp:getContentSize().height/2), "ai_lock.png", {anchorCcp=ccp(0.5,0.5), scale=0.7}) -- 锁的图标
            local scaleX=self.curTabIdx==i and 1 or (btn2:getContentSize().width/btn1:getContentSize().width)
            local scaleY=self.curTabIdx==i and 1 or (btn2:getContentSize().height/btn1:getContentSize().height)
            maskSp:setScaleX(scaleX)
            maskSp:setScaleY(scaleY)
        end
        

        table.insert(self.redTb, redSp)
        self:refreshRed()

        local cfgIndex = vo.cfgVersion
        if cfgIndex == 6 or cfgIndex == 7 or cfgIndex >= 9 then
            cfgIndex = 5
        end
        local btnLb=G_addWrapLb(self.bgLayer, ccp(btnX+2-btnW*0.5, sy + 20), getlocal("ac_hhjj_tab"..i.."_v"..cfgIndex,{cfg.everyRate[i]*100}), G_getLS(18,16), btnW-4, {anchorCcp=ccp(0,1), lbType="center", fColor=colorTb[i]})
        table.insert(self.tabTb, {btn1, btn2, redSp, maskSp})
        if btnLb:getContentSize().height >= descLbHeight then
            descLbHeight = btnLb:getContentSize().height
        end
        
    end

    -- 四个按钮下边的一行文本
    local descStr = getlocal("ac_hhjj_lb19_v2",{cfg.activeDays, cfg.gemsCost[self.curTabIdx], cfg.propsWorth[self.curTabIdx]})
    self.descLb3 = G_addWrapLb(self.bgLayer, ccp(G_SW/2, sy + 20 - descLbHeight - 5), descStr, G_getLS(20,18), G_SW-10, {anchorCcp=ccp(0.5,1), lbType="center", fColor=G_ColorBlue})

    self.tvW=G_SW
    self.tvH=sy-descLbHeight-115+5-self.descLb3:getContentSize().height
    self.tvLen=#cfg.fundList[self.curTabIdx]
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,115), self.layerNum+1, CCSizeMake(self.tvW, self.tvH), callFun, callFun2, 118, self.tvLen)
end

function acHhjjDialog_v2:tvHandler(cell,idx,cellH)
    local vo=acHhjjVoApi:getAcVo()
    local cfg=vo.acCfg.fundList[self.curTabIdx][idx+1]
    local info=vo.get[self.curTabIdx][idx+1]
    local curDay=acHhjjVoApi:getCurDay()

    local bkg=G_addSp(cell, ccp(10, cellH-5), "acHhjj_cellBkg.jpg", {anchorCcp=ccp(0,1)} )
    local bkgW=G_getW(bkg)
    local bkgH=G_getH(bkg)

    local itemW=80
    local sy=bkgH*0.5
    local dayLb=G_addLb(bkg, ccp(38, sy), idx+1, 30, {anchorCcp=ccp(0.5,0.5)})

    local function callBack(selTb)
        self:updateUI()
    end

    local function selectRd(a,b,tag)
        if curDay<0 then
            acHhjjVoApi:showReward(self.layerNum+1, callBack, self.curTabIdx)
            return false
        end
        return true
    end
    if info and info[2] and info[2]>0 then
        -- G_addSp(bkg, ccp(80, sy), "blueBg.png", {anchorCcp=ccp(0,0.5)})
        local rd=FormatItem(cfg.r2, true, true)[info[2]]
        G_addItem(bkg, self.layerNum+1, ccp(80, sy), itemW, rd, {callFun=selectRd, anchorCcp=ccp(0,0.5), touchNum=2, tag=idx+1, isShowNum=true, isHideInfoPanelNum=true})
        G_addSp(bkg, ccp(80, sy-itemW*0.5), "acHhjj_quan.png", {anchorCcp=ccp(0,0)})
    else
        G_addSp(bkg, ccp(80, sy), "acHhjj_kuang4.png", {layerNum=self.layerNum, touchNum=2, callFun=selectRd, anchorCcp=ccp(0,0.5), tag=idx+1, scale=80/150})
        G_addSp(bkg, ccp(80, sy-itemW*0.5), "acHhjj_quan.png", {anchorCcp=ccp(0,0)})
    end
    
    local sx=160
    local rdTb=FormatItem(cfg.r1, true, true)
    for k,v in pairs(rdTb) do
        sx=sx+(itemW+5)
        G_addItem(bkg, self.layerNum, ccp(sx, sy), itemW, v, {anchorCcp=ccp(0,0.5), touchNum=2, tag=k, isShowNum=true, isHideInfoPanelNum=true})
    end
    
    if info[1]==1 then
        G_addSp(bkg, ccp(bkgW-2, 2), "ac_pfzm_3.png", {anchorCcp=ccp(1,0)})
    end

    if curDay>idx+1 and info[1]==0 then
        G_addScale9Sp(bkg, ccp(0, 0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(bkgW, bkgH), {anchorCcp=ccp(0,0), opacity=180} )
    end

    if curDay==idx+1 then
        G_addScale9Sp(cell, ccp(0, cellH+5), "acHhjj_kuang2.png", CCRect(35,30,1,1), CCSizeMake(bkgW+20, bkgH+20), {anchorCcp=ccp(0,1)} )
    end
end

function acHhjjDialog_v2:refreshRed()
    for i=1,4 do
        if self.redTb[i] then
            if acHhjjVoApi:canRewardByDay(i)==true then
                self.redTb[i]:setOpacity(255)
            else
                self.redTb[i]:setOpacity(0)
            end
        end
    end
end

function acHhjjDialog_v2:refreshBtn()
    local vo=acHhjjVoApi:getAcVo()
    local curDay=acHhjjVoApi:getCurDay()
    local costNum=vo.acCfg.gemsCost[self.curTabIdx]
    local function jsFun()
        G_goToDialog("gb", self.layerNum+1, true)
    end
    local function buyFun()
        local costNum=vo.acCfg.gemsCost[self.curTabIdx]
        local function realSwitchSubTab(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.hhjj then
                acHhjjVoApi:updateData(sData.data.hhjj)
                
                local costNum=vo.acCfg.gemsCost[self.curTabIdx]
                local diffGems = playerVoApi:getGems()-costNum
                playerVoApi:setValue("gems",diffGems)

                G_dadian2("achhjj_buy_"..self.curTabIdx)

                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_hhjj_lb14"),30,nil,true)
                self:updateUI()
            end
        end
        
        local function callFun()
            socketHelper:hhjj_unlock(self.curTabIdx, realSwitchSubTab)
        end
        G_checkGem(costNum,getlocal("ac_hhjj_lb16",{costNum}),self.layerNum+1,callFun)
    end
    local function drawFun()
        local function realSwitchSubTab(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.hhjj then
                acHhjjVoApi:updateData(sData.data.hhjj)
                
                G_dadian2("achhjj_draw_"..self.curTabIdx)
                FormatItem2(sData.data.hhjj.reward, true, true)
                self:updateUI()
            end
        end
        socketHelper:get(self.curTabIdx, realSwitchSubTab)
    end
    if self.jsBtn==nil then
        local btnY=20
        self.jsBtn=G_addBtn(self.bgLayer, self.layerNum+1, ccp(G_SW*0.5, btnY), getlocal("ac_hhjj_lb9"), "ac_common_btn3.png", "ac_common_btn4.png", jsFun, {anchorCcp=ccp(0.5,0)})

        self.buyBtn=G_addBtn(self.bgLayer, self.layerNum+1, ccp(G_SW*0.5, btnY), getlocal("ac_hhjj_lb13"), "ac_common_btn3.png", "ac_common_btn4.png", buyFun, {anchorCcp=ccp(0.5,0)})
        self.buySp=G_addSp(self.bgLayer, ccp(G_SW*0.5-10, 80), "IconGold.png", {anchorCcp=ccp(1,0)})
        self.buyLb=G_addLb(self.bgLayer, ccp(G_SW*0.5-10, 82), "", G_getLS(20,16), {anchorCcp=ccp(0,0)})

        self.drawBtn=G_addBtn(self.bgLayer, self.layerNum+1, ccp(G_SW*0.5, btnY), getlocal("daily_scene_get"), "ac_common_btn3.png", "ac_common_btn4.png", drawFun, {anchorCcp=ccp(0.5,0), enabled=false})
        self.descLb=G_addLb(self.bgLayer, ccp(G_SW*0.5, 82), "", G_getLS(20,16), {anchorCcp=ccp(0.5,0)})

    end

    self.jsBtn:setVisible(false)
    self.buyBtn:setVisible(false)
    self.buySp:setVisible(false)
    self.buyLb:setString("")
    self.drawBtn:setVisible(false)
    self.drawBtn:setEnabled(false)
    self.descLb:setString("")

    if acHhjjVoApi:getCurDay()<0 then
        if vo.gems<vo.acCfg.gemsRecharge[self.curTabIdx] then
            self.jsBtn:setVisible(true) --激活
            self.descLb:setString(getlocal("ac_hhjj_lb10", {vo.acCfg.gemsRecharge[self.curTabIdx]}))
        else
            if vo.unlock[self.curTabIdx]==0 then
                self.buyBtn:setVisible(true) --解锁
                self.buySp:setVisible(true)
                self.buyLb:setString(vo.acCfg.gemsCost[self.curTabIdx])
            else
                self.descLb:setString(getlocal("ac_hhjj_lb11")) --等待领取
                self.drawBtn:setVisible(true)
            end
        end
    else
        if vo.unlock[self.curTabIdx]==0 then
            self.descLb:setString(getlocal("ac_hhjj_lb12")) --未解锁
            self.drawBtn:setVisible(true)
        else
            if vo.get[self.curTabIdx][curDay][1]==0 then
                self.drawBtn:setEnabled(true)
                self.drawBtn:setVisible(true)
                self.descLb:setString("") --未领取
            else
                self.drawBtn:setVisible(true)
                self.descLb:setString(getlocal("activity_hadReward")) --已领取
            end
        end
    end
end

function acHhjjDialog_v2:refreshPro()
    local vo=acHhjjVoApi:getAcVo()
    local len=#vo.acCfg.gemsRecharge
    local midx=1/(len-1)

    if self.prop==nil then
        local sy=G_SH-290
        
        -- 当前充值
        self.gemLb=G_addLb(self.bgLayer, ccp(G_SW*0.5, sy+26), getlocal("ac_hhjj_lb7", {vo.gems}), G_getLS(22,18), {anchorCcp=ccp(0.5, 0.5), childNum=3})
        G_addScale9Sp(self.bgLayer, ccp(G_SW*0.5, sy+26), "acHhjj_curExchangeTxtBg.png", CCRect(45,13,1,1), CCSizeMake(self.gemLb:getContentSize().width + 30, self.gemLb:getContentSize().height), {anchorCcp=ccp(0.5, 0.5), childNum=2} )

        -- 进度条底
        local proBkg = CCSprite:createWithSpriteFrameName("acHhjj_proBkg.png");
        proBkg:setAnchorPoint(ccp(0.5, 0.5));
        proBkg:setPosition(ccp(G_SW/2, sy - 35));
        proBkg:setScaleX(0.8)
        self.bgLayer:addChild(proBkg, 3);

        --进度条
        self.prop = CCProgressTimer:create(CCSprite:createWithSpriteFrameName("acHhjj_pro.png"));
        self.prop:setType(kCCProgressTimerTypeBar);
        self.prop:setMidpoint(ccp(0,0));
        self.prop:setBarChangeRate(ccp(1,0));
        self.prop:setAnchorPoint(ccp(0.5,0.5));
        self.prop:setPosition(ccp(G_SW/2, sy - 35));
        self.prop:setScaleX(0.8)
        self.bgLayer:addChild(self.prop, 4)

        local proW=G_getW(proBkg)*0.8
        for i=1,len do
            local pSp = (i==len and "acHhjj_proPoint2.png" or "acHhjj_proPoint1.png")
            G_addSp(self.bgLayer, ccp(85+(i-1)*proW*midx, sy - 35), pSp, {anchorCcp=ccp(0.5,0.5), childNum=5})
            local valueStr = vo.acCfg.gemsRecharge[i]
            if valueStr == 0 then
                valueStr = getlocal("daily_lotto_tip_2")
            end

            local lb = G_addLb(self.bgLayer, ccp(85+(i-1)*proW*midx, sy + 5), valueStr, 22, {anchorCcp=ccp(0.5,1), childNum=3})
            -- 数字下面的底
            G_addScale9Sp(self.bgLayer, ccp(lb:getPositionX(), lb:getPositionY()), "acHhjj_numberTxtBg.png", CCRect(5,5,1,1), CCSizeMake(lb:getContentSize().width + 10, lb:getContentSize().height + 5), {anchorCcp=ccp(0.5,1), childNum=2})
        end
    end
    local function gerNexNum(i)
        if i<1 then
            return 0
        end
        return vo.acCfg.gemsRecharge[i]
    end

    local function getPer()
        local pW=100/(len - 1)
        local per=0
        for i=1,len do
            local preNum=gerNexNum(i-1)
            local curNum=gerNexNum(i)
            
            if vo.gems>=curNum then
                per=per+pW
            else
                per=per+(vo.gems-preNum)/(curNum-preNum)*pW
                return per - pW
            end
        end
        return per - pW
    end
    local per = getPer() 
    self.prop:setPercentage(per);

    self.gemLb:setString(getlocal("ac_hhjj_lb7", {vo.gems}))
end

function acHhjjDialog_v2:updateUI()
    local vo = acHhjjVoApi:getAcVo()
    if self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)

        for i=1,4 do
            if acHhjjVoApi:canRewardByDay(i)==true then
                self.tabTb[self.curTabIdx][3]:setOpacity(255)
            else
                self.tabTb[self.curTabIdx][3]:setOpacity(0)
            end
        end
        self:refreshPro()
        self:refreshBtn()
        self:refreshRed()
    end
end

function acHhjjDialog_v2:dispose()
    G_rp("public/achhjj")
    G_rp("public/achhjj_v2")
    G_rp("public/aczglb")
    G_rp("public/acpfzm")
end
