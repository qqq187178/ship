acFgtxDialog=commonDialog:new()

function acFgtxDialog:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    return nc
end 

function acFgtxDialog:initTableView()
    local function realSwitchSubTab(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.fgtx then
            acFgtxVoApi:updateData(sData.data.fgtx)
            
            self:initTitle()
            self:updateUI()
        end
    end
    socketHelper:fgtx_refresh(realSwitchSubTab)
end

function acFgtxDialog:initTitle()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    local vo=acFgtxVoApi:getAcVo()
    local cfg=vo.acCfg

    local bkg = G_addSp_noPlist(self.bgLayer, "public/ac_fgtxBkg.jpg", ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight - 80), {anchorCcp=ccp(0.5,1), childNum=8, layerNum=self.layerNum, touchNum=3})
    local bkgW=bkg:getContentSize().width
    local bkgH=bkg:getContentSize().height

    if G_getLS(true, false) then
        G_addAcTime(bkg, vo.st, vo.acEt, ccp(120, bkgH - 15), {fColor=G_ColorWhite, anchorCcp=ccp(0,0.5), type=3, fsize=20})
    else
        G_addAcTime(bkg, vo.st, vo.acEt, ccp(320, bkgH - 15), {anchorCcp=ccp(0.5,0.5), type=1, fsize=18})
    end
    G_addInfoBtn(bkg, self.layerNum, ccp(bkgW - 30, bkgH - 25), 3, "ac_fgtx_info",{touchNum=5, scale=0.8})

    local function showItem()
        local r={fgtx={{fgtx=1,index=1}}}
        local item=FormatItem(r)[1]
        item.iconbg="blueBg.png"
        propInfoDialog:create(sceneGame,item,self.layerNum+1)
    end
    G_addSp(bkg, ccp(bkgW-60,30), "ac_fgtx_zs.png", {scale=0.5, anchorCcp=ccp(1,0.5), layerNum=self.layerNum, callFun=showItem})
    self.hasLb=G_addLb(bkg, ccp(bkgW-70, 30), "x"..vo.score, 25, {anchorCcp=ccp(0,0.5)})

    local sy = bkg:getPositionY()-bkg:getContentSize().height-10
    self.tvW=G_VisibleSizeWidth
    self.tvH=sy
    local cellH=self.tvH
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,0), nil, CCSizeMake(G_VisibleSizeWidth, sy-20), callFun, callFun2, cellH, 1)
end

function acFgtxDialog:tvHandler(cell,idx,cellH)
    local vo = acFgtxVoApi:getAcVo()
    local bkg1=G_addScale9Sp(self.bgLayer, ccp(10, self.tvH), "ac_fgtx_bkg.png", CCRect(50, 50, 1, 1), CCSizeMake(620, 200), {anchorCcp=ccp(0,1), childNum=8, layerNum=self.layerNum} )
    local bkg1W=bkg1:getContentSize().width
    local bkg1H=bkg1:getContentSize().height

    local proX=50
    local proY=bkg1H-60
    local loadingProgress = CCProgressTimer:create(CCSprite:createWithSpriteFrameName("ac_fgtx_pro.png"));
    loadingProgress:setType(kCCProgressTimerTypeBar);
    loadingProgress:setMidpoint(ccp(0,0));
    loadingProgress:setBarChangeRate(ccp(1,0));
    loadingProgress:setAnchorPoint(ccp(0,0.5));
    loadingProgress:setPercentage(vo.drawNum/4*100);
    loadingProgress:setPosition(proX, proY);
    bkg1:addChild(loadingProgress,2)

    local loadingBg = CCSprite:createWithSpriteFrameName("ac_fgtx_proBkg.png");
    loadingBg:setAnchorPoint(ccp(0,0.5));
    loadingBg:setPosition(proX, proY);
    bkg1:addChild(loadingBg,1);

    local function showRewardFun(tag)
        G_showReward_new(self.layerNum+1, CCSizeMake(600, 500), nil, nil, {}, {vo.acCfg.rewardList[tag].r}, getlocal("ac_jjhd_award"))
    end
    local function drawFun(tag)
        local function realSwitchSubTab(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.fgtx then
                acFgtxVoApi:updateData(sData.data.fgtx)
                FormatItem2(sData.data.fgtx.reward, true, true)
                self:updateUI()
                G_dadian2("ac_fgtx_draw1_"..tag)
            end
        end
        socketHelper:fgtx_reward(realSwitchSubTab)
    end
    local proW=loadingBg:getContentSize().width
    for i=1,5 do
        local need=vo.acCfg.rewardList[i].need
        local bx=proX+proW/4*(i-1)+10
        local fColor=nil

        local boxPic="ac_fgtx_box"..i..".png"
        if vo.drawNum<i then
            if vo.score>=need and vo.drawNum+1==i then
                fColor=G_ColorEquipGreen
                G_addBtn(bkg1, self.layerNum, ccp(bx, proY), "", boxPic, boxPic, drawFun, {scale=100/150, anchorCcp=ccp(0.5,0.5), tag=i, childNum=5})
            else
                if vo.drawNum+1==i then
                    fColor=G_ColorRed
                end
                G_addBtn(bkg1, self.layerNum, ccp(bx, proY), "", boxPic, boxPic, showRewardFun, {scale=100/150, anchorCcp=ccp(0.5,0.5), tag=i, childNum=5})
            end
        else
            local btn=G_addBtn(bkg1, self.layerNum, ccp(bx, proY), "", boxPic, boxPic, showRewardFun, {scale=100/150, anchorCcp=ccp(0.5,0.5), tag=i, childNum=5})
            btn:setEnabled(false)
            local btn2=G_addBtn(bkg1, self.layerNum, ccp(bx, proY), "", boxPic, boxPic, showRewardFun, {scale=100/150, anchorCcp=ccp(0.5,0.5), tag=i, childNum=6})
            btn2:setOpacity(1)
        end

        local function showItem()
            local r={fgtx={{fgtx=1,index=1}}}
            local item=FormatItem(r)[1]
            item.iconbg="blueBg.png"
            propInfoDialog:create(sceneGame,item,self.layerNum+1)
        end
        G_addSp(bkg1, ccp(bx+6,proY-60), "ac_fgtx_zs.png", {scale=0.5, anchorCcp=ccp(1,0.5), layerNum=self.layerNum, callFun=showItem})
        G_addLb(bkg1, ccp(bx+5, proY-60), "x"..need, 22, {fColor=fColor, anchorCcp=ccp(0,0.5)})
    end

    G_addWrapLb(bkg1, ccp(bkg1W*0.5, 30), getlocal("ac_fgtx_lb1"), G_getLS(22,18), bkg1W-20, {fColor=ccc3(227,139,105), anchorCcp=ccp(0.5,0.5), lbType="center"})

    -- item

    local sy = self.tvH-bkg1H-40
    self.tvH2=sy
    local len2=#vo.acCfg.taskList
    local cellH2=120
    local function callFun(cell,idx,cellH)
        self:tvHandler2(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv2 = G_addTv(cell, ccp(0,50), self.layerNum, CCSizeMake(self.tvW, sy), callFun, callFun2, cellH2, len2)
end

function acFgtxDialog:tvHandler2(cell,idx,cellH)
    local vo = acFgtxVoApi:getAcVo()
    local taskTb=acFgtxVoApi:getTaskInfo()[idx+1]
    local cfg=taskTb.cfg
    local info=taskTb.info
    local bkg=G_addSp(cell, ccp(self.tvW*0.5, cellH), "ac_fgtx_itemBkg.png", {anchorCcp=ccp(0.5,1)})
    local bkgW=bkg:getContentSize().width
    local bkgH=bkg:getContentSize().height

    local taskName=getlocal("ac_fgtx_task_"..cfg.type, {info[1], cfg.value})
    G_addLb(bkg, ccp(5,cellH-5), taskName, G_getLS(22,18), {anchorCcp=ccp(0,1)})

    local function showItem()
        local r={fgtx={fgtx=1}}
        local item=FormatItem(r)[1]
        item.iconbg="blueBg.png"
        propInfoDialog:create(sceneGame,item,self.layerNum+1)
    end
    G_addSp(bkg, ccp(70,50), "ac_fgtx_zs.png", {scale=1, anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, callFun=showItem})
    G_addLb(bkg, ccp(80,20), "x"..cfg.scores, 22, {anchorCcp=ccp(0,0.5)})

    local rd=FormatItem(cfg.r)
    local itemW1=70
    local midW1=10
    local sx=180
    for k,v in pairs(rd) do
        G_addItem(bkg, self.layerNum, ccp(sx+(k-1)*(itemW1+midW1),8), itemW1, v, {anchorCcp=ccp(0.5,0), touchNum=2, isShowNum=true})
        -- G_addLb(bkg, ccp(sx+(k-1)*(itemW1+midW1),110), 20, {anchorCcp=ccp(0.5,0.5)})
    end

    local function drawFun(tag)
        local taskTb=acFgtxVoApi:getTaskInfo()[tag]
        local cfg=taskTb.cfg
        local function realSwitchSubTab(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.fgtx then
                acFgtxVoApi:updateData(sData.data.fgtx)
                FormatItem2(sData.data.fgtx.reward, true, true)
                self:updateUI()
                G_dadian2("ac_fgtx_draw2_"..cfg.order)
            end
        end
        socketHelper:fgtx_task(cfg.order, realSwitchSubTab)
    end
    local function goto()
        if cfg.type=="gb" then
            G_goToDialog("gb", self.layerNum+1, true)
        else
            G_goToDialog2("heroAdjutant", self.layerNum+1, true)
        end
    end
    local canDraw=info[1]>=cfg.value and info[2]<1
    if info[2]>0 then
        local btn=G_addBtn(bkg, self.layerNum, ccp(bkgW-10, 20), getlocal("activity_hadReward"), "common_cb_btn.png", "common_cb_btnDown.png", drawFun, {anchorCcp=ccp(1,0), tag=idx+1, childNum=2})
        btn:setEnabled(false)
    elseif canDraw then
        G_addBtn(bkg, self.layerNum, ccp(bkgW-10, 20), getlocal("daily_scene_get"), "common_cy_btn.png", "common_cy_btnDown.png", drawFun, {anchorCcp=ccp(1,0), tag=idx+1, childNum=2})
    else
        G_addBtn(bkg, self.layerNum, ccp(bkgW-10, 20), getlocal("activity_heartOfIron_goto"), "common_cb_btn.png", "common_cb_btnDown.png", goto, {anchorCcp=ccp(1,0), tag=idx+1, childNum=2})
    end
end

function acFgtxDialog:tick()
    if acFgtxVoApi:isToday()==false then
        local function realSwitchSubTab(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.fgtx then
                acFgtxVoApi:updateData(sData.data.fgtx)
                
                self:updateUI()
            end
        end
        socketHelper:fgtx_refresh(realSwitchSubTab)
    end
end

function acFgtxDialog:updateUI()
    local vo = acFgtxVoApi:getAcVo()
    if self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)

        self.hasLb:setString("x"..vo.score)
    end
end

function acFgtxDialog:dispose()
    
end
