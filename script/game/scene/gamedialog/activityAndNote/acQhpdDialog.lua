acQhpdDialog=commonDialog:new()

function acQhpdDialog:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    self.curShowDay=acQhpdVoApi:getDay()
    self.curDay=acQhpdVoApi:getDay()
    return nc
end 

function acQhpdDialog:tick()
    local day=acQhpdVoApi:getDay()
    if self.curDay~=day then
        self:updateUI()
        self.curDay=day
    end
end

function acQhpdDialog:initTableView()
    local function realSwitchSubTab(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.qhpd then
            acQhpdVoApi:updateData(sData.data.qhpd)
            
            self:initTitle()
            self:updateUI()
        end
    end
    socketHelper:qhpd_refresh(realSwitchSubTab)
end

function acQhpdDialog:initTitle()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    local vo=acQhpdVoApi:getAcVo()
    local cfg=vo.acCfg

    local bannerStr = "public/ac_qhpd_bkg.jpg"
    if vo and vo.version == 3 then
        bannerStr ="public/ac_qhpd_bkg_v3.jpg"
    end
    local bkg = G_addSp_noPlist(self.bgLayer, bannerStr, ccp(G_SW*0.5,G_SH-80), {anchorCcp=ccp(0.5,1), childNum=8, layerNum=self.layerNum, touchNum=5})
    local bkgW=bkg:getContentSize().width
    local bkgH=bkg:getContentSize().height

    G_addAcTime(bkg, vo.st, vo.acEt, ccp(380, bkgH - 15), {anchorCcp=ccp(0.5,0.5), type=1, fsize=20})
    G_addInfoBtn(bkg, self.layerNum, ccp(bkgW-35, bkgH-35), 4, "ac_qhpd_info",{touchNum=5, scale=0.8})
    local descStr="ac_qhpd_desc"
    if vo and vo.version>1 then
        descStr="ac_qhpd_desc_v"..vo.version
        if vo.version == 6 then
            descStr="ac_qhpd_desc_v5"
        end
    end
    G_addWrapLb(bkg, ccp(430, 55), getlocal(descStr), G_getLS(22,18), 380, {anchorCcp=ccp(0.5,0.5)})

    -- tv
    self.tvW=G_SW
    self.tvH=bkg:getPositionY()-bkg:getContentSize().height-5
    local len=1
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,0), nil, CCSizeMake(G_SW, self.tvH), callFun, callFun2, self.tvH, len)
end

function acQhpdDialog:tvHandler(cell,idx,cellH)
    local vo=acQhpdVoApi:getAcVo()

    -- btn
    local function dayHandler(a,b,tag)
        print(tag,"tag....")
        if tag~=self.curShowDay and tag<=self.curDay then
            self.curShowDay=tag
            self:updateUI()
        elseif tag>self.curDay then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_jntt_lb4",{tag}),30)
        end
    end

    local btnY=self.tvH
    for k,v in pairs(vo.dayTb) do
        local btnX=5.8+(k-1)*(121+5.8)
        local btnPic= k==self.curShowDay and "ac_qhpd_btn2.jpg" or "ac_qhpd_btn1.jpg"
        if k>self.curDay then
            btnPic="ac_qhpd_btn3.jpg"
        end
        local btn=G_addSp(cell, ccp(btnX,btnY), btnPic, {anchorCcp=ccp(0,1), layerNum=self.layerNum, callFun=dayHandler, touchNum=3, tag=k})
        local btnW=btn:getContentSize().width
        local btnH=btn:getContentSize().height
        local btnStr=getlocal("ac_qhpd_lb6", {k})
        G_addLb(btn, ccp(btnW*0.5, btnH*0.5), btnStr, G_getLS(22,16), {anchorCcp=ccp(0.5,0.5)})
    end

    -- bottom
    local bottomBkg=G_addSp_noPlist(cell, "public/allianceDomain/aD_contentBg.jpg", ccp(G_SW*0.5,0), {anchorCcp=ccp(0.5,0), childNum=8})
    local bottomBkgW=bottomBkg:getContentSize().width
    local bottomBkgH=bottomBkg:getContentSize().height
    G_addScale9Sp(bottomBkg, ccp(0,0), "BlackAlphaBg.png", CCRect(22, 18, 2, 1), CCSizeMake(bottomBkgW, bottomBkgH), {anchorCcp=ccp(0,0), opacity=200, touchNum=5, layerNum=self.layerNum})
    
    self:initPro(bottomBkg)

    -- cell
    local cellH2=170
    local tvH2=self.tvH-56-bottomBkgH
    local len=#vo.dayTb[self.curShowDay]
    local function callFun(cell,idx,cellH)
        self:tvHandler2(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv2 = G_addTv(cell, ccp(0,bottomBkgH+5), self.layerNum, CCSizeMake(G_SW, tvH2), callFun, callFun2, cellH2, len, {touchNum=5})
end

function acQhpdDialog:tvHandler2(cell, idx, cellH)
    local vo=acQhpdVoApi:getAcVo()
    local curDayTb=vo.dayTb[self.curShowDay]
    local cfg=curDayTb[idx+1].cfg
    local info=curDayTb[idx+1].info
    local buyNum=info[1]
    local drawNum=info[2]
    local sRd=info[4] or 0
    local drawState=0 --0未完成 1可领取 2已领取
    if buyNum>drawNum then
        drawState=1
    elseif buyNum>0 and drawNum>0 then
        drawState=2
    elseif drawNum > buyNum then
        drawState=2
    end
    -- if sRd==0 then
    --     sRd=G_getCache("ac_qhpd_"..self.curShowDay.."_"..(idx+1)) or 0
    --     sRd=tonumber(sRd) or 0
    --     vo.dayTb[self.curShowDay][idx+1].info[4]=sRd
    -- end

    local bkg=G_addSp(cell, ccp(G_SW*0.5, cellH), "ac_qhpd_cellBkg.png", {anchorCcp=ccp(0.5,1)})
    local bkgW=bkg:getContentSize().width
    
    local descStr="ac_qhpd_gift_name"..cfg.price
    if vo and vo.version>1 then
        if vo.version == 3 then
            descStr=descStr.."_v2"
        elseif vo.version == 6 then
            descStr=descStr.."_v5"
        else
            descStr=descStr.."_v"..vo.version
        end
    end
    G_addWrapLb(bkg, ccp(5, cellH-18), getlocal(descStr), G_getLS(22,18), 600, {anchorCcp=ccp(0,0.5)})
    local lby=cellH-55
    G_addWrapLb(bkg, ccp(G_getLS(60,10), lby), getlocal("ac_qhpd_lb1"), G_getLS(22,16), 220, {fColor=G_ColorYellow, anchorCcp=ccp(0,0.5)})
    G_addWrapLb(bkg, ccp(360, lby), getlocal("ac_qhpd_lb2"), G_getLS(22,16), 160, {fColor=G_ColorBlue, anchorCcp=ccp(0.5,0.5)})

    local itemY=50
    -- item1
    local rdTb=FormatItem(cfg.r)
    if #rdTb>1 then
        local function showRewardFun()
            G_showReward_new(self.layerNum+1, CCSizeMake(600, 500), nil, nil, {}, {cfg.r}, getlocal("ac_jjhd_award"))
        end
        G_addSp(bkg, ccp(76, itemY), "blueBg.png", {touchNum=2, scale=0.8, anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, callFun=showRewardFun})
    else
        G_addItem(bkg, self.layerNum, ccp(76, itemY), 80, rdTb[1], {anchorCcp=ccp(0.5,0.5), touchNum=2, isShowNum=true, showFdj=true, touchNum=4})
    end
    
    -- item2
    local itemTb=cfg.choiceR
    local itemW1=80
    local midW1=20
    local len1=#itemTb
    local sx=80+G_getCenterSx(475, itemW1, len1, midW1)

    --显示奖励预览
    local function showRewardFun3(layerNum,dialogSize,tag,sureFun,titleTb,rdTb,titleStr)
      local td = acQhpdRewardDialog:new(sureFun)
      local params = {layerNum = layerNum+1, titleStr = titleStr, width = dialogSize.width, boxTag=tag, titleTb=titleTb, rdTb=rdTb, height = dialogSize.height, noTouch=true}
      td:init(params)
    end

    local function selectSureFun(tag)
        print("select......", tag)
        vo.dayTb[self.curShowDay][idx+1].info[4]=tag
        -- G_setCache("ac_qhpd_"..self.curShowDay.."_"..(idx+1), tag)
        local recordPoint=self.tv2:getRecordPoint()
        self.tv2:reloadData()
        self.tv2:recoverToRecordPoint(recordPoint)
    end

    local function showRewardFun2(a,b,tag)
        local rdTb=vo.acCfg.choiceReward[itemTb[tag]]
        showRewardFun3(self.layerNum+1, CCSizeMake(600, 500), tag, selectSureFun, {}, {rdTb}, getlocal("ac_jjhd_award"))
    end

    for k,v in pairs(itemTb) do
        G_addSp(bkg, ccp(sx+(k-1)*(itemW1+midW1), itemY), cfg.iconbg, {scale=0.8, anchorCcp=ccp(0.5,0.5)})
        local icon=G_addSp(bkg, ccp(sx+(k-1)*(itemW1+midW1), itemY), "ac_qhpd_box"..k..".png", {touchNum=2, scale=0.8, anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, callFun=showRewardFun2, tag=k})

        if sRd~=0 and sRd==k then
            G_addSp(icon, ccp(3,3), "ac_yhhz_gou_bkg.png", {anchorCcp=ccp(0,0), scale=1.6})
            G_addSp(icon, ccp(5,5), "ac_yhhz_gou.png", {anchorCcp=ccp(0,0)})
        end
    end

    local function buyFun()
        local parStr=(zgmatchCfg.qhpd+cfg.price-1).."_"..self.curShowDay.."_"..(idx+1)
        G_goZeroPay(cfg.price,parStr,self.layerNum)
    end

    local function drawFun(tag)
        local function realSwitchSubTab(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.qhpd then
                acQhpdVoApi:updateData(sData.data.qhpd)

                FormatItem2(sData.data.qhpd.reward, true, true,nil,nil,false)
                
                local recordPoint=self.tv2:getRecordPoint()
                self.tv2:reloadData()
                self.tv2:recoverToRecordPoint(recordPoint)

                G_dadian2("ac_qhpd_"..self.curShowDay.."_"..(idx+1))
            end
        end
        
        local six=vo.dayTb[self.curShowDay][idx+1].info[4]
        if six==0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_qhpd_lb7"),30)
        else
            socketHelper:qhpd_get(self.curShowDay, idx+1, six, realSwitchSubTab)
        end
    end

    if drawState==0 and cfg.price~=0 then
        if self.curDay==self.curShowDay then
            local btnStr=acQhpdVoApi:getBtnPrice(cfg.price)
            G_addBtn(bkg, self.layerNum, ccp(bkgW-10, itemY), btnStr, "common_cb_btn.png", "common_cb_btnDown.png", buyFun, {anchorCcp=ccp(1,0.5)})
        else
            local btn=G_addBtn(bkg, self.layerNum, ccp(bkgW-10, itemY), getlocal("ac_qhpd_lb8"), "common_cy_btn.png", "common_cy_btnDown.png", drawFun, {anchorCcp=ccp(1,0.5)})
            btn:setEnabled(false)
        end
    elseif drawState==1 and cfg.price~=0 then
        G_addBtn(bkg, self.layerNum, ccp(bkgW-10, itemY), getlocal("ac_anniversary2_btn_get"), "ac_qhpd_btn4.png", "ac_qhpd_btn5.png", drawFun, {anchorCcp=ccp(1,0.5), tag=idx+1})
    elseif drawState ~= 2 and cfg.price==0 then
        G_addBtn(bkg, self.layerNum, ccp(bkgW-10, itemY), getlocal("daily_lotto_tip_2"), "ac_qhpd_btn4.png", "ac_qhpd_btn5.png", drawFun, {anchorCcp=ccp(1,0.5), tag=idx+1})
    else
        local btn=G_addBtn(bkg, self.layerNum, ccp(bkgW-10, itemY), getlocal("ac_anniversary2_btn_got"), "common_cb_btn.png", "common_cb_btnDown.png", drawFun, {anchorCcp=ccp(1,0.5)})
        btn:setEnabled(false)
    end
end

function acQhpdDialog:initPro(bkg)
    local bkgW=bkg:getContentSize().width
    local bkgH=bkg:getContentSize().height

    local vo=acQhpdVoApi:getAcVo()
    local cfgTb=vo.acCfg.totalReward
    local len=#cfgTb
    local curDayNum=vo.buyDay
    local maxDayNum=cfgTb[len].needDays

    G_addLb(bkg, ccp(20, bkgH-10), getlocal("ac_qhpd_lb5",{curDayNum}), G_getLS(22,16), {anchorCcp=ccp(0,1)})

    local proX=120
    local proY=bkgH-90
    local proSp = CCProgressTimer:create(CCSprite:createWithSpriteFrameName("common_bar1.png"));
    proSp:setType(kCCProgressTimerTypeBar);
    proSp:setMidpoint(ccp(0,0));
    proSp:setBarChangeRate(ccp(1,0));
    proSp:setAnchorPoint(ccp(0,0.5));
    proSp:setPosition(proX, proY);
    bkg:addChild(proSp,2)

    local baseNum=cfgTb[1].needDays
    local curNum=math.max(0, curDayNum-baseNum)
    local maxNum=maxDayNum-baseNum
    local midNum=1/(#cfgTb-1)
    local curPro=0
    for k,v in pairs(cfgTb) do
        if k>1 then
            local needNum=v.needDays-baseNum
            if curNum>=needNum then
                curPro=curPro+midNum
            else
                local preNum=cfgTb[k-1].needDays-baseNum
                curPro=curPro+(curNum-preNum)/needNum
            end
        end
    end
    proSp:setPercentage(curPro*100)

    local loadingBg = CCSprite:createWithSpriteFrameName("common_bar2.png");
    loadingBg:setAnchorPoint(ccp(0,0.5));
    loadingBg:setPosition(proX, proY);
    bkg:addChild(loadingBg,1);

    local function showRewardFun(tag)
        G_showReward_new(self.layerNum+1, CCSizeMake(600, 500), nil, nil, {}, {vo.acCfg.totalReward[tag].r}, getlocal("ac_jjhd_award"))
    end
    local function drawFun(tag)
        local function realSwitchSubTab(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.qhpd then
                acQhpdVoApi:updateData(sData.data.qhpd)
                FormatItem2(sData.data.qhpd.reward, true, true)
                self:updateUI()
                G_dadian2("ac_qhpd_t"..tag)
            end
        end
        socketHelper:qhpd_total(tag, realSwitchSubTab)
    end
    local proW=loadingBg:getContentSize().width
    for k,v in pairs(cfgTb) do
        local bx=proX+proW/(len-1)*(k-1)+10
        local bx2=bx-80
        local boxPic="ac_fgtx_box"..k..".png"
        if curDayNum>=v.needDays and vo.total[k]==0 then
            G_addBtn(bkg, self.layerNum+1, ccp(bx2, proY), "", boxPic, boxPic, drawFun, {proSpanchorCcp=ccp(0.5,0.5), tag=k, childnum=2})
        elseif curDayNum<v.needDays then
            G_addBtn(bkg, self.layerNum+1, ccp(bx2, proY), "", boxPic, boxPic, showRewardFun, {proSpanchorCcp=ccp(0.5,0.5), tag=k, childnum=2})
        else
            local btn=G_addBtn(bkg, self.layerNum+1, ccp(bx2, proY), "", boxPic, boxPic, showRewardFun, {proSpanchorCcp=ccp(0.5,0.5), tag=k, childnum=2})
            btn:setEnabled(false)
            local btn2=G_addBtn(bkg, self.layerNum+1, ccp(bx2, proY), "", boxPic, boxPic, showRewardFun, {proSpanchorCcp=ccp(0.5,0.5), tag=k, childnum=2})
            btn2:setOpacity(1)
        end

        G_addSp(bkg, ccp(bx+6,proY-60), "ac_qhpd_lbBkg.png", {anchorCcp=ccp(0.5,0.5), childNum=3})
        G_addLb(bkg, ccp(bx+5, proY-60), getlocal("ac_qhpd_lb3",{v.needDays}), G_getLS(22,16), {anchorCcp=ccp(0.5,0.5), childNum=4})
    end

    local descStr="ac_qhpd_lb4"
    if vo and vo.version>1 then
        descStr="ac_qhpd_lb4_v"..vo.version
        if vo.version == 3 then
            descStr="ac_qhpd_lb4_v2"
        end
        if vo.version == 6 then
            descStr="ac_qhpd_lb4_v5"
        end
    end
    G_addWrapLb(bkg, ccp(bkgW*0.5, 35), getlocal(descStr), G_getLS(22,18), 600, {fColor=G_ColorBlue, anchorCcp=ccp(0.5,0.5), lbType="center"})
end

function acQhpdDialog:update()
    if self and self.tv2 then
        local recordPoint=self.tv2:getRecordPoint()
        self.tv2:reloadData()
        self.tv2:recoverToRecordPoint(recordPoint)
    end
end

function acQhpdDialog:updateUI()
    local vo = acQhpdVoApi:getAcVo()
    if self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function acQhpdDialog:dispose()
    self.curShowDay=1
end
