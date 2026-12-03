acDybjjDialog={}

function acDybjjDialog:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    self.timeLbTb={}
    self.btn1Tb={}
    self.btn2Tb={}
    self.clkTimeTb={}
    self.lastTimeLbTb={}
    self.rewardCfg = {}

    G_ap("public/acdybjj",1,true)
    G_ap("public/acDybjj2")

    return nc
end 

function acDybjjDialog:showDialog(layerNum)
    local function ttcallFun(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            local acVo = dailyActivityVoApi:getActivityVo("dybjj")
            acVo:updateSpecialData(sData.data.dybjj)

            local td = acDybjjDialog:new()
            local dialog = td:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,getlocal("activity_dybjj_title"),true,layerNum + 1)
            sceneGame:addChild(dialog,layerNum)
        end
    end
    socketHelper:dybjj_refresh(ttcallFun)
end

function acDybjjDialog:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.bgLayer:setContentSize(CCSizeMake(G_SW,G_SH-80-140))
    self.layerNum=layerNum
    self.parent=parent
    self.rewardCfg = G_clone(dybjjCfg.rewardList)
    

    self:refreshData()
    
    self.initFlag = true
    return self.bgLayer
end

function acDybjjDialog:refreshData()
    local function ttcallFun(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.dybjj then
            local acVo = acFFAcVoApi:getActivityVo("dybjj")
            acVo:updateSpecialData(sData.data.dybjj)
            self:initTableView()
        end
    end
    socketHelper:dybjj_refresh(ttcallFun)
end

function acDybjjDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    local function sortFunc(a, b)
        if a.order and b.order and tonumber(a.order) and tonumber(b.order) then
            return a.order < b.order
        end
    end

    local function sortFuncRetun(a, b) -- 添加逆序 做等级限制显示用 [2021/06/11 by wangdongqi]
        if a.order and b.order and tonumber(a.order) and tonumber(b.order) then
            return a.order > b.order
        end
    end
    table.sort(self.rewardCfg,sortFuncRetun)

    local size  = SizeOfTable(self.rewardCfg) -- 等级限制处理
    local stanSimple = 0 -- 移除数量标志
    for i = size , 1 , -1 do
        local acCfg = self.rewardCfg[i]
        if playerVoApi:getPlayerLevel() < acCfg.lv then
            table.remove(self.rewardCfg, i)
            stanSimple = 1 + stanSimple
        else
            self.rewardCfg[i].order =  self.rewardCfg[i].order - stanSimple
        end
    end

    table.sort(self.rewardCfg,sortFunc)
    self.turnTb={}
    local vo = acDybjjVoApi:getAcVo()
    local cfg=self.rewardCfg

    local infoKey="dybjj"
    local sy=G_getH(self.bgLayer)
    local titleW = G_SW-40
    local titleH = 150
    local keyIdx = string.find(infoKey,"_")
    local key = keyIdx and string.sub(infoKey,1,keyIdx-1) or infoKey
    local vo = activityVoApi:getActivityVo(key)
    local backSprie = G_addSp(self.bgLayer, ccp(0, sy), "ac_dybjj_titlebkg.png", {anchorCcp=ccp(0,1)} )
    
    local xx,lbv=G_addLabelView(backSprie, self.layerNum, ccp(120, 130), CCSizeMake(titleW-120,80), getlocal("ac_"..infoKey.."_desc"))
    lbv:setColor(ccc3(101,227,254))
    local infoBtn=G_addInfoBtn(backSprie, self.layerNum, ccp(G_getW(backSprie)-35, G_getH(backSprie)-35), 4, "ac_"..infoKey.."_info")
    infoBtn:setScale(0.8)

    local sy = G_getH(self.bgLayer)-155
    self.tvW=G_SW
    self.tvH=220
    self.tvLen=SizeOfTable(cfg)
    local cellH=self.tvH
    local len=self.tvLen
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,20), self.layerNum, CCSizeMake(G_VisibleSizeWidth, sy-20), callFun, callFun2, cellH, len)

    -- local function pcallFun(event, parmTb)
    --     local product_name=parmTb[1]
    --     local idx=Split(product_name,"_")[2]
    --     self:payFun(idx)
    -- end
    -- eventDispatcher:addEventListener("pay.dybjj",pcallFun)
end

function acDybjjDialog:tvHandler(cell,idx,cellH)
    local cfg=self.rewardCfg[idx+1]
    local colorTb={ccc3(133,234,195), ccc3(117,173,227), ccc3(238,194,85), ccc3(216,136,214)}
    -- local pidx=idx+1>4 and 4 or (idx+1)
    local pidx=cfg.bgColor
    local color = colorTb[pidx]
    local topBkg=G_addScale9Sp(cell, ccp(G_SW*0.5, cellH*0.5), "ac_dybjj_bkg"..pidx..".png", CCRect(10,10,1,1), CCSizeMake(G_SW-12, cellH-10), {anchorCcp=ccp(0.5,0.5)} )
    local tw=G_getW(topBkg)
    local th=G_getH(topBkg)
    local btnState=acDybjjVoApi:getBtnState(cfg.index) --0购买 1领取 2已购买

    -- icon
    local sx,sy=90, th*0.5
    local lightSp=G_addSp(topBkg, ccp(sx, sy), "ac_dybjj_l"..pidx..".png" , {anchorCcp=ccp(0.5,0.5), isOneOne=true})
    E_rotateBy(lightSp, 360, 8, {isForever=true})
    local iocn=G_addSp(topBkg, ccp(sx, sy), "ac_dybjj_icon"..cfg.icon..".png" , {anchorCcp=ccp(0.5,0.5), isOneOne=false})
    G_addOneEff(topBkg, ccp(sx, sy), 15, "ac_dybjj_le",{delay=0.07, isblend=true})

    if btnState==0 then
        if G_isUS()==false then
            local  tmpStoreCfg=G_getPayCfg("platCfgStoreCfg")
            if tmpStoreCfg==nil then
                tmpStoreCfg=localCfg
            end
            local  mPrice=tmpStoreCfg["gold"][7-cfg.price]
            local iconScale = 0.5
            local vipPic = G_addSp(topBkg, ccp(10, 20), "vipPoint.png",{scale=iconScale, anchorCcp=ccp(0, 0.5)})
            local addVipLb = G_addLb(topBkg, ccp(vipPic:getPositionX() + G_getW(vipPic)*iconScale, vipPic:getPositionY()), mPrice, 20)

        end
    else
        self.lastTimeLbTb[idx+1]=G_addLb(topBkg, ccp(10, 5), "", G_getLS(20,16), {anchorCcp=ccp(0,0)})
    end

    local titleLb=G_addWrapLb(topBkg, ccp(tw-16, th-20), getlocal("ac_dybjj_t"..(cfg.index)), G_getLS(20,16), 280, {anchorCcp=ccp(1,0.5), lbType="center"})
    if G_getLS(true, false)==true then
        local descLb=G_addWrapLb(topBkg, ccp(260, th*0.5+20), getlocal("ac_dybjj_d"..(cfg.index)), 24, 300, {anchorCcp=ccp(0,0), lbType="center", fColor=ccc3(254,246,172)})
        local descLb2=G_addWrapLb(topBkg, ccp(tw-6, th*0.5+20), getlocal("ac_dybjj_d2"..(cfg.index)), 18, 300, {anchorCcp=ccp(1,1), lbType="center", fColor=ccc3(254,246,172)})
    else
        local descLb=G_addWrapLb(topBkg, ccp(280, th*0.5+20), getlocal("ac_dybjj_d"..(cfg.index)), 18, 350, {anchorCcp=ccp(0,0), lbType="center", fColor=ccc3(254,246,172)})
        local descLb2=G_addWrapLb(topBkg, ccp(tw-6, th*0.5+20), getlocal("ac_dybjj_d2"..(cfg.index)), 16, 350, {anchorCcp=ccp(1,1), lbType="center", fColor=ccc3(254,246,172)})
    end
    local timeLb=G_addLb(topBkg, ccp(tw*0.62, 56), "", G_getLS(20,16), {anchorCcp=ccp(0.5,0), fColor=color})

    self.timeLbTb[idx+1]=timeLb

    local bkg2=self:initBkg2(topBkg, cell, cfg.order)
    bkg2:setPosition(9999,0)
    self:initBtn(topBkg, cfg.order, bkg2)

    if self.turnTb[idx+1]==nil then
        self.turnTb[idx+1]=btnState==1
    end
    if self.turnTb[idx+1]==true then
        topBkg:setPosition(9999,0)
        bkg2:setPosition(G_SW*0.5, self.tvH*0.5)
    else
        bkg2:setPosition(9999,0)
        topBkg:setPosition(G_SW*0.5, self.tvH*0.5)
    end

    if cfg.isNew == 1 then
        G_addSp(topBkg,ccp(450,50),"ac_dybjj_new.png",{anchorCcp=ccp(0.5,0.5)})
    end
end

function acDybjjDialog:initBkg2(topBkg, cell, idx)
    local vo = acDybjjVoApi:getAcVo()
    local cfg=self.rewardCfg[idx]
    local info=vo.info[cfg.index]
    local ridx=info.r==2 and 2 or 1
    local colorTb={ccc3(133,234,195), ccc3(117,173,227), ccc3(238,194,85), ccc3(216,136,214)}
    -- local pidx=idx+1>4 and 4 or (idx+1)
    local pidx = cfg.bgColor
    local color = colorTb[pidx]
    local topBkg2=G_addScale9Sp(cell, ccp(G_SW*0.5, self.tvH*0.5), "ac_dybjj_bkg2"..pidx..".png", CCRect(10,10,1,1), CCSizeMake(G_SW-12, self.tvH-10), {anchorCcp=ccp(0.5,0.5), childNum=10} )
    local tw=G_getW(topBkg2)
    local th=G_getH(topBkg2)

    local overTime=base.serverTime-info.et
    local limitTime=self.rewardCfg[idx].timeLimit
    if overTime>=0 and overTime<limitTime and info.r<2 then
        ridx=2
    end

    -- reward
    local rdLb=G_addWrapLb(topBkg2, ccp(16, th-20), getlocal("ac_dybjj_lb4"), 20, 280, {anchorCcp=ccp(0,0.5), lbType="center"})
    local needTb=FormatItem(cfg["r"..ridx], true, true)
    local itemW1=68
    local midW1=15
    local len1=#needTb
    local sx=G_getCenterSx(330, itemW1, len1, midW1)
    
    for k,v in pairs(needTb) do
        local icon=G_addItem(topBkg2, self.layerNum, ccp(sx+(k-1)*(itemW1+midW1),th-95), 100, v, {anchorCcp=ccp(0.5,0.5), touchNum=5, isShowNum=true})
        icon:setScale(0.68)
    end

    local  tmpStoreCfg=G_getPayCfg("platCfgStoreCfg")
    if tmpStoreCfg==nil then
        tmpStoreCfg=localCfg
    end
    local  mPrice=tmpStoreCfg["gold"][7-cfg.price]

    local sy=20
    local xxlb=G_addLb(topBkg2, ccp(320, sy), G_getLS(getlocal("ac_dybjj_lb9"), ""), G_getLS(20,14), {anchorCcp=ccp(0,0.5)})
    local vipSp=G_addSp(topBkg2, ccp(G_getPx(xxlb)+G_getW(xxlb)+5, sy), "vipPoint.png" , {anchorCcp=ccp(0,0.5), scale=0.5})
    local addVipLb=G_addLb(topBkg2, ccp(G_getPx(vipSp)+G_getW(vipSp)*0.5, sy), mPrice, 20, {anchorCcp=ccp(0,0.5)})
    if G_isGermony()==false then
        local gemSp=G_addSp(topBkg2, ccp(G_getPx(addVipLb)+G_getW(addVipLb)+10, sy), "IconGold.png" , {anchorCcp=ccp(0,0.5)})
        local gemLb=G_addLb(topBkg2, ccp(G_getPx(gemSp)+G_getW(gemSp), sy), mPrice, 20, {anchorCcp=ccp(0,0.5)})
    end
    
    -- shuxing
    local titleLb=G_addWrapLb(topBkg2, ccp(330, th-20), getlocal("ac_dybjj_lb3"), G_getLS(20,18), 280, {anchorCcp=ccp(0,1), fColor=color})
    local sxTb=cfg["privilege"..ridx]
    local sy=th-50
    for k,v in pairs(sxTb) do
        local buffName=G_getHxBuffName(v)
        local lb=G_addWrapLb(topBkg2, ccp(335, G_getLS(sy,sy+5)), buffName, G_getLS(18,14), 280, {anchorCcp=ccp(0,1), fColor=ccc3(254,246,172)})
        sy=sy-G_getH(lb)
    end

    self.clkTimeTb[idx]=0
    self:initBtn(topBkg, idx, topBkg2, true)
    if cfg.isNew == 1 then
        G_addSp(topBkg2,ccp(220,50),"ac_dybjj_new.png",{anchorCcp=ccp(0.5,0.5)})
    end

    return topBkg2
end

function acDybjjDialog:initBtn(bkg, idx, bkg2, isF)
    local cfg=self.rewardCfg[idx]
    local six=cfg.price
    local moneyNum=G_getMoney_ac(six)
    local getGoldNum=G_getGold_ac(six)
    local btnState=acDybjjVoApi:getBtnState(cfg.index) --0购买 1领取 2已购买
    local function clkHandler(tag)
        if btnState==1 then
            local function realSwitchSubTab(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true and sData.data.dybjj then
                    acDybjjVoApi:updateData(sData.data.dybjj)
                    FormatItem2(sData.data.dybjj.reward, true ,true)

                    self:updateUI()
                end
            end
            socketHelper:dybjj_reward(cfg.index,realSwitchSubTab)
        elseif btnState==0 then
            if G_isUS()==true then
                local function realSwitchSubTab(fn, data)
                    local ret, sData = base:checkServerData(data)
                    if ret == true and sData.data.dybjj then
                        acDybjjVoApi:updateData(sData.data.dybjj)
                        -- FormatItem2(sData.data.dybjj.reward, true ,true)

                        playerVoApi:setGems(playerVoApi:getGems()-cfg.gems)

                        self:updateUI()
                    end
                end
                socketHelper:dybjj_buy(cfg.index,realSwitchSubTab)

                local function callFun()
                    socketHelper:aitroop_speed(1, costNum, realSwitchSubTab)
                end
                G_checkGem(costNum,getlocal("aiTroops_lb63",{timeNum,costNum}),self.layerNum,callFun)
            else
                local cfg=self.rewardCfg[tag]
                local six=cfg.price
                local parStr=(zgmatchCfg.dybjj+six-1).."_"..(cfg.index)
                if G_curPlatName()=="0" then
                    ------- 直购测试接口 --------
                    local function callBack()
                        G_closeAllCommonDialog()
                    end
                    socketHelper:test_pay_zg(callBack,parStr,0)
                    ----- 直购测试接口 --------
                else
                    G_goZeroPay(six,parStr,self.layerNum)
                    self.clkTimeTb[idx]=30
                    self.btn1Tb[idx]:setEnabled(false)
                    self.btn2Tb[idx]:setEnabled(false)
                    self.parent:close()
                end
            end
        end
    end
    
    local btnEnable=true
    local payCfg=G_getPayCfg("platCfgStoreCfg")
    local mType=payCfg.moneyType[GetMoneyName()]
    local btnStr=getlocal("ac_dybjj_lb1",{moneyNum,mType})
    local btnPic1="ac_dybjj_btn1.png"
    local btnPic2="ac_dybjj_btn2.png"
    if btnState==1 then
        if isF==true then
            btnPic1="ac_dybjj_btn3.png"
            btnPic2="ac_dybjj_btn4.png"
            btnStr=getlocal("ac_anniversary2_btn_get")
        else
            btnEnable=false
            btnStr=getlocal("hasBuy")
        end 
    elseif btnState==2 then
        btnEnable=false
        if isF==true then
            btnStr=getlocal("ac_anniversary2_btn_got")
        else
            btnStr=getlocal("hasBuy")
        end
    elseif G_isUS()==true then
        btnStr=getlocal("ac_dybjj_lb6", {cfg.gems})
    end

    local function clkHandler2()
        if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            self:fanEff(bkg, bkg2, idx, isF)
        end
    end
    local function clkHandler3()
        if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            self:fanEff(bkg, bkg2, idx, isF)
        end
    end

    local btn
    if isF==true then
        btn=G_addBtn(bkg2, self.layerNum, ccp(G_getW(bkg)*0.25, 5), btnStr, btnPic1, btnPic2, clkHandler,{anchorCcp=ccp(0.5,0), tag=idx, lbTag=99, touchNum=3})
        -- local infoBtn=G_addBtn(bkg2, self.layerNum, ccp(46, 2), "", "ac_dybjj_sanjiao2.png", "ac_dybjj_sanjiao2.png", clkHandler3,{anchorCcp=ccp(1,0)})
        -- infoBtn:setOpacity(0)
        G_addScale9Sp(bkg2, ccp(0, 0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_getW(bkg2), G_getH(bkg2)), {anchorCcp=ccp(0,0), opacity=0, callFun=clkHandler3, layerNum=self.layerNum, touchNum=2} )

        self.btn2Tb[idx]=btn
    else
        btn=G_addBtn(bkg, self.layerNum, ccp(G_getW(bkg)*0.76, 5), btnStr, btnPic1, btnPic2, clkHandler,{anchorCcp=ccp(1,0), tag=idx, lbTag=99, touchNum=3})
        -- local infoBtn=G_addBtn(bkg, self.layerNum, ccp(G_SW-18, 2), "", "ac_dybjj_sanjiao.png", "ac_dybjj_sanjiao.png", clkHandler2,{anchorCcp=ccp(1,0)})
        -- infoBtn:setOpacity(0)
        G_addScale9Sp(bkg, ccp(0, 0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_getW(bkg2), G_getH(bkg2)), {anchorCcp=ccp(0,0), opacity=0, callFun=clkHandler2, layerNum=self.layerNum, touchNum=2} )

        self.btn1Tb[idx]=btn
    end
    btn:setEnabled(btnEnable)

    -- 按钮上的红点
    local redPointIcon = LuaCCScale9Sprite:createWithSpriteFrameName("NumBg.png",CCRect(17, 17, 1, 1),function()end)
    redPointIcon:setPosition(ccp(btn:getContentSize().width-2,50))
    redPointIcon:setScale(0.8)
    btn:addChild(redPointIcon,1)
    if btnState==1 then
        redPointIcon:setVisible(true)
    else
        redPointIcon:setVisible(false)
    end

    local btnLb = tolua.cast(btn:getChildByTag(99),"CCLabelTTF")
    btnLb:setColor(ccc3(112,55,55))
end

function acDybjjDialog:fanEff(bkg1, bkg2, idx, isF)
    local bkg=isF==true and bkg1 or bkg2
    local parentSp=bkg:getParent()
    local bw=G_getW(bkg)
    local bh=G_getH(bkg)
    local cx=G_getPx(bkg)
    local cy=G_getPy(bkg)

    local cfg=self.rewardCfg[idx]
    local pidx = cfg.bgColor
    -- local pidx=idx+1>4 and 4 or (idx+1)

    -- 底色放大4倍
    local maskSp=G_addSp(parentSp, ccp(cx, cy), "ac_dybjj_b"..pidx..".png" , {anchorCcp=ccp(0.5,0.5), scale=4, isOneOne=true, childNum=20})
    --  缩放：X轴：100%-1% 0.2秒 
    E_scaleTo(maskSp, 0, 0.2, nil, nil, 1)
    --  X轴：1%-100% 0.125秒    
    E_scaleTo(maskSp, 1, 0.25, nil, nil, 1)
    -- 透明度：0%-100% 0.2秒
    E_fadeIn(maskSp, 0.2)
    -- 100%-0%    0.25秒
    E_fadeOut(maskSp, 0.25)

    -- 翻牌动画开始后延迟0.375秒播放扫光序列帧动画，播放速度0.04秒每张图
    local function delayFun()
        -- 扫光放大一倍
        if isF==true then
            local lightSp=G_addOneEff(parentSp, ccp(G_SW*0.5, self.tvH*0.5), 13, "ac_dybjj_lightEff", {anchorCcp=ccp(0.5,0.5), scale=-2, delay=0.04, isblend=true, isOne=true, childNum=30})
            lightSp:setScaleY(-2.2)
        else
            local lightSp=G_addOneEff(parentSp, ccp(G_SW*0.5, self.tvH*0.5), 13, "ac_dybjj_lightEff", {anchorCcp=ccp(0.5,0.5), scale=2, delay=0.04, isblend=true, isOne=true, childNum=30})
            lightSp:setScaleY(2.1)
        end
    end
    E_dealyFun(parentSp, 0.375, delayFun)
    
    -- 标题光放大一倍
    local tPosTb=isF==true and ccp(bw-310,self.tvH+6) or ccp(0,self.tvH+5)
    local titleSp=G_addSp(parentSp, tPosTb, "ac_dybjj_t"..pidx..".png" , {anchorCcp=ccp(0,1), scale=2, isOneOne=true, opacity=0, childNum=21})
    if isF==true then
        titleSp:setFlipX(true)
    end
    -- 标题透明度动画：（翻牌动画开始后延迟0.4秒）
    -- 0%-100%  0.17秒
    E_fadeIn(titleSp, 0.17, nil, 0.45)
    -- 100%-0%  0.5秒
    E_fadeOut(titleSp, 0.5, nil, 0.17+0.45)

    local function rcallFun()
        if isF==true then
            bkg2:setScaleX(1)
            bkg2:setPosition(9999,0)
            bkg:setScaleX(0)
            bkg:setPosition(G_SW*0.5, self.tvH*0.5)
            self.turnTb[idx]=false
        else
            bkg:setScaleX(1)
            bkg:setPosition(9999,0)
            bkg2:setScaleX(0)
            bkg2:setPosition(G_SW*0.5, self.tvH*0.5)
            self.turnTb[idx]=true
        end
        -- 缩放： X轴：1%-100% 0.25秒 
        E_scaleTo(bkg, 1, 0.25, nil, nil, 1)
    end
    local bsp1=isF==true and bkg2 or bkg1
    -- 缩放：X轴：100%-1% 0.2秒 （然后消失）
    E_scaleTo(bsp1, 0, 0.2, rcallFun, nil, 1)
end

function acDybjjDialog:tick()
    if self.initFlag ~= true then
        return
    end
    if self.upUiFlag == true then
        return
    end

    local needRefresh=false
    local vo = acDybjjVoApi:getAcVo()
    for k,v in pairs(self.timeLbTb) do
        local infoIndex = self.rewardCfg[k].index
        local info=vo.info[infoIndex] or {et=0}
        local overTime=base.serverTime-info.et
        local limitTime=self.rewardCfg[k].timeLimit

        if v then
            if overTime==0 or overTime==limitTime then
                needRefresh=true
            end
            if info.st>0 and overTime>0 and overTime<limitTime and info.r<2 then
                local timeStr=GetTimeStrWithMinUnit(limitTime-overTime)
                v:setString(getlocal("ac_dybjj_lb2", {timeStr}))
            else
                v:setString("")
            end
        end
    end

    if needRefresh==true then
        self:updateUI()
    end

    for k,v in pairs(self.lastTimeLbTb) do
        if v then
            local infoIndex = self.rewardCfg[k].index
            local info=vo.info[infoIndex]
            local lastTime=info.et-base.serverTime
            if lastTime>0 then
                local str=GetTimeStrWithMinUnit(lastTime)
                v:setString(getlocal("ac_dybjj_lb8",{str}))
            else
                v:setString("")
            end
        end
    end

    for k,v in pairs(self.clkTimeTb) do
        if v and v>0 then
            local btnLb1 = tolua.cast(self.btn1Tb[k]:getChildByTag(99),"CCLabelTTF")
            local btnLb2 = tolua.cast(self.btn2Tb[k]:getChildByTag(99),"CCLabelTTF")
            self.clkTimeTb[k]=self.clkTimeTb[k]-1
            btnLb1:setString(self.clkTimeTb[k])
            btnLb2:setString(self.clkTimeTb[k])
            if self.clkTimeTb[k]==0 then
                self.btn1Tb[k]:setEnabled(true)
                self.btn2Tb[k]:setEnabled(true)

                local cfg=self.rewardCfg[k]
                local moneyNum=G_getMoney_ac(cfg.price)

                local payCfg=G_getPayCfg("platCfgStoreCfg")
                local mType=payCfg.moneyType[GetMoneyName()]
                local btnStr=getlocal("ac_dybjj_lb1",{moneyNum,mType})
                btnLb1:setString(btnStr)
                btnLb2:setString(btnStr)
            end
        end
    end
end

-- function acDybjjDialog:payFun(idx)
--     local function ttcallFun(fn,data)
--         local ret,sData=base:checkServerData(data)
--         if ret==true then
--             local acVo = dailyActivityVoApi:getActivityVo("dybjj")
--             acVo:updateSpecialData(sData.data.dybjj)
  
--             self:updateUI()
--         end
--     end
--     socketHelper:dybjj_refresh(ttcallFun)
-- end

function acDybjjDialog:updateUI()
    print("updateUI.......")
    self.upUiFlag = true
    if self.tv then
        self.timeLbTb={}
        self.btn1Tb={}
        self.btn2Tb={}
        self.clkTimeTb={}
        self.lastTimeLbTb={}
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
    self.upUiFlag = false
end

function acDybjjDialog:dispose()
    -- eventDispatcher:removeEventListener("pay.dybjj",self.update)
    self.timeLbTb={}
    self.btn1Tb={}
    self.btn2Tb={}
    self.clkTimeTb={}
    self.initFlag = nil
    self.upUiFlag = nil
    G_rp("public/acdybjj",2)
    G_rp("public/acDybjj2")
end
