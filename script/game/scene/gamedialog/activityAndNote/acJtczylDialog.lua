acJtczylDialog=commonDialog:new()

function acJtczylDialog:new()
    spriteController:addPlist("public/acPdd.plist")
    spriteController:addTexture("public/acPdd.png")
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    return nc
end 

function acJtczylDialog:initTableView()
    local function realSwitchSubTab(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.jtczyl then
            acJtczylVoApi:updateData(sData.data.jtczyl)
            
            self:initTitle()
            self:updateUI()
        end
    end
    socketHelper:jtczyl_refresh(realSwitchSubTab)
end

function acJtczylDialog:initTitle()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    local vo=acJtczylVoApi:getAcVo()
    local cfg=vo.acCfg

    local sy=G_VisibleSizeHeight-80
    local bkg = G_addSp_noPlist(self.bgLayer, "public/ac_jtczyl_bkg.jpg", ccp(G_VisibleSizeWidth*0.5,sy), {anchorCcp=ccp(0.5,1), layerNum=self.layerNum, touchNum=4})
    local bkgW=bkg:getContentSize().width
    local bkgH=bkg:getContentSize().height
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_VisibleSizeWidth-30, sy-25), 3, "ac_jtczyl_info")
    G_addAcTime(bkg, vo.st, vo.et, ccp(380,bkgH-30), {anchorCcp=ccp(0.5,0.5), type=1, fsize=22})
    G_addSp(bkg, ccp(380,bkgH-75), "ac_jtczyl_line.png", {anchorCcp=ccp(0.5, 0.5)})
    G_addLabelView(bkg, self.layerNum, ccp(180,bkgH-130), CCSizeMake(420,50), getlocal("ac_jtczyl_desc"), {fontsize=18})

    sy=sy-210
    self:initPro(sy)

    local lb=G_addLb(bkg, ccp(10,20), getlocal("ac_jtczyl_lb1"), 20, {anchorCcp=ccp(0,0.5)})
    local goldSp=G_addSp(bkg, ccp(lb:getPositionX()+lb:getContentSize().width, lb:getPositionY()), "IconGold.png", {anchorCcp=ccp(0, 0.5)})
    self.hasLb=G_addLb(bkg, ccp(goldSp:getPositionX()+goldSp:getContentSize().width, lb:getPositionY()), vo.gems, 20, {anchorCcp=ccp(0,0.5)})

    sy = G_VisibleSizeHeight-80-bkgH-100
    self.tvW=G_VisibleSizeWidth
    self.tvH=sy-25
    self.tvLen=#cfg.taskList[1]
    local cellH=155
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,25), self.layerNum, CCSizeMake(self.tvW, self.tvH), callFun, callFun2, cellH, self.tvLen)

    self:updateUI()
end

function acJtczylDialog:initPro(sy)
    local vo=acJtczylVoApi:getAcVo()
    local cfg=vo.acCfg
    local bkgSx = 170

    local rechTb2=G_clone(cfg.giftList)
    local rechTb={}
    rechTb[1]=rechTb2[1].rechargeNum
    rechTb[2]=rechTb2[1].rechargeNum
    rechTb[3]=rechTb2[2].rechargeNum
    rechTb[4]=rechTb2[3].rechargeNum
    local maxNum=rechTb[#rechTb]
    local curNum=G_getDFProNum(vo.gems, maxNum, rechTb)
    local bkgSp,proSp,proLb = G_addPro(self.bgLayer, ccp(bkgSx, sy), "ac_jtczyl_pro.png", "ac_jtczyl_proBkg.png", curNum, maxNum)
    local bkgW=bkgSp:getContentSize().width
    local bkgH=bkgSp:getContentSize().height
    local midW=bkgW/(#rechTb-1)

    self.boxSpTb={}
    self.lightSpTb={}
    for k,v in pairs(rechTb) do
        if k>1 then
            local sx= bkgSx + midW*(k-1)
            --可领取特效
            local lightSp = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
            lightSp:setAnchorPoint(ccp(0.5, 0.5))
            lightSp:setPosition(sx,sy+10)
            self.bgLayer:addChild(lightSp, 1)
            -- 缩放
            local lightScale = (80+k*20) / lightSp:getContentSize().width
            lightSp:setScale(lightScale)
            local acRotate = CCRotateBy:create(1, 90)
            local acForever = CCRepeatForever:create(acRotate)
            lightSp:runAction(acForever)
            self.lightSpTb[k]=lightSp
            lightSp:setVisible(false)

            local function openBoxFun(a,b,tag)
                local function realSwitchSubTab(fn, data)
                    local ret, sData = base:checkServerData(data)
                    if ret == true and sData.data.jtczyl then
                        acJtczylVoApi:updateData(sData.data.jtczyl)
                        FormatItem2(sData.data.jtczyl.r, true, true)
                        self:updateUI()
                    end
                end
                if vo.gems>=cfg.giftList[k-1].rechargeNum and vo.person[k-1]==0 then
                    socketHelper:jtczyl_person(k-1, realSwitchSubTab)
                else
                    local rd1=cfg.giftList[tag-1].r
                    local tlb1=getlocal("ac_jtczyl_lb3")
                    G_showReward_new(self.layerNum+1, CCSizeMake(600, 400), nil, nil, {}, {rd1}, tlb1)
                end
            end
            local boxSp=G_addSp(self.bgLayer, ccp(sx,sy+10), self:getBoxPic(k), {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, touchNum=5, callFun=openBoxFun, tag=k})
            local bkgSp=G_addSp(self.bgLayer, ccp(sx-10,sy-35), "IconGold.png", {anchorCcp=ccp(1, 1)})
            G_addLb(self.bgLayer, ccp(sx-10,sy-35), v, 22, {anchorCcp=ccp(0,1)})
            self.boxSpTb[k-1]=boxSp
        end
    end
end

function acJtczylDialog:getBoxPic(idx)
    local vo=acJtczylVoApi:getAcVo()
    local boxPic=""
    if vo.person[idx-1]==1 then
        if idx==2 then
            boxPic="ac_jtczyl_box11.png"
        elseif idx==3 then
            boxPic="ac_jtczyl_box22.png"
        else
            boxPic="ac_jtczyl_box33.png"
        end
    else
        if idx==2 then
            boxPic="ac_jtczyl_box1.png"
        elseif idx==3 then
            boxPic="ac_jtczyl_box2.png"
        else
            boxPic="ac_jtczyl_box3.png"
        end
    end
    return boxPic
end

function acJtczylDialog:sortIdx(idx)
    local vo=acJtczylVoApi:getAcVo()
    local cfg=vo.acCfg
    local selectIdx=self.selectedTabIndex+1
    local taskCfgTb=cfg.taskList[selectIdx]
    local drawNumTb=vo.legion.rnum[selectIdx]
    local drawNum_personTb=vo.atask[selectIdx]
    local maxDrawNum=cfg.rGetLimit
    local curData={vo.legion.gold, vo.legion.consume, vo.legion.pnum}
    local curNum=curData[selectIdx]

    local idxTb={}
    for k,v in pairs(taskCfgTb) do
        local maxNum=taskCfgTb[k].rechargeNum
        local idx2=k
        if drawNum_personTb[k] and drawNum_personTb[k]==1 then
            idx2=10000+k--自己领取了
        elseif drawNumTb[k] and drawNumTb[k]>=maxDrawNum then
            idx2=10000+k--数量不足
        elseif curNum<maxNum then
            idx2=1000+k
        else
            idx2=k
        end
        table.insert(idxTb, {idx=k-1, idx2=idx2})
    end

    local function sortFunc(a,b)
        if a and b and a.idx2 and b.idx2 then
            return tonumber(a.idx2)<tonumber(b.idx2)
        end
    end
    table.sort(idxTb,sortFunc)

    return idxTb[idx+1].idx
end

function acJtczylDialog:tvHandler(cell,idx,cellH)
    idx=self:sortIdx(idx)
    local vo=acJtczylVoApi:getAcVo()
    local cfg=vo.acCfg
    local selectIdx=self.selectedTabIndex+1
    local taskCfg=cfg.taskList[selectIdx][idx+1]
    local drawNum=vo.legion.rnum[selectIdx][idx+1] or 0
    local drawNum_person=vo.atask[selectIdx][idx+1] or 0
    local maxDrawNum=cfg.rGetLimit
    local maxNum=taskCfg.rechargeNum
    local curData={vo.legion.gold, vo.legion.consume, vo.legion.pnum}
    local curNum=curData[selectIdx]
    curNum=math.min(curNum,maxNum)
    -- "gold":2400,     --军团累计充值
    -- "pnum":0,        --充值人数
    -- "consume":2400   -- 军团累计消费

    local bkgW=600
    local bkgH=152
    local bkg = G_addScale9Sp(cell, ccp(20,cellH-bkgH), "ac_jtczyl_cell.png", CCRect(350,bkgH,1,1), CCSizeMake(bkgW, bkgH))

    local taskName=G_getTaskName(cfg.taskType[selectIdx], {curNum,maxNum})
    G_addLb(bkg, ccp(5,bkgH-16), taskName, G_getLS(22,18), {anchorCcp=ccp(0,0.5)})

    local rdTb = FormatItem( taskCfg.r, true ,true)
    for k,v in pairs(rdTb) do
        G_addItem(cell, self.layerNum, ccp(30+90*(k-1), 20), 80, v, {anchorCcp=ccp(0,0), isShowNum=true, showFdj=true})
    end

    local function drawFun()
        local function realSwitchSubTab(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.jtczyl then
                acJtczylVoApi:updateData(sData.data.jtczyl)
                FormatItem2(sData.data.jtczyl.r, true, true)
                self:updateUI()
            end
        end
        if curNum<maxNum and selectIdx~=2 then
            G_goToDialog("gb",self.layerNum,true)
        else
            socketHelper:jtczyl_alliance(selectIdx, idx+1, realSwitchSubTab)
        end
    end
    local btnStr=getlocal("play_lottery")
    if drawNum_person>0 then
        btnStr=getlocal("ac_anniversary2_btn_got")
    else
        if drawNum>=maxDrawNum then
            btnStr=getlocal("backstage30005")
        elseif curNum<maxNum and selectIdx~=2 then
            btnStr=getlocal("ac_lighttower_tab1_btn2")
        end
    end
    local btnX=bkgW-G_getLS(80,100)
    local drawBtn = G_addBtn(bkg, self.layerNum, ccp(btnX,20), btnStr, "acPdd_btn3.png", "acPdd_btn4.png", drawFun, {anchorCcp=ccp(0.5,0)})
    if drawNum_person>0 or drawNum>=maxDrawNum then
        drawBtn:setEnabled(false)
    else
        drawBtn:setEnabled(true)
        if selectIdx==2 and curNum<maxNum then
            drawBtn:setEnabled(false)
        end
    end

    G_addLb(bkg, ccp(btnX,80), getlocal("ac_jtczyl_lb2",{maxDrawNum-drawNum, maxDrawNum}), G_getLS(22,18), {anchorCcp=ccp(0.5,0)})
end

function acJtczylDialog:updateUI()
    local vo = acJtczylVoApi:getAcVo()
    local cfg = vo.acCfg
    if self.tv then
        self.tvLen=#cfg.taskList[self.selectedTabIndex+1]
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)

        self.boxSpTb[1]:initWithSpriteFrameName(self:getBoxPic(2))
        self.boxSpTb[2]:initWithSpriteFrameName(self:getBoxPic(3))
        self.boxSpTb[3]:initWithSpriteFrameName(self:getBoxPic(4))

        self.hasLb:setString(vo.gems)
        for k,v in pairs(cfg.giftList) do
            local lightSp=self.lightSpTb[k+1]
            if lightSp then
                if vo.gems>=v.rechargeNum and vo.person[k]==0 then
                    lightSp:setVisible(true)
                else
                    lightSp:setVisible(false)
                end
            end
        end
        
    end
end

function acJtczylDialog:resetTab()
    local index=0
    for k,v in pairs(self.allTabs) do
         local  tabBtnItem=v

         if index==0 then
         tabBtnItem:setPosition(110,G_VisibleSizeHeight-430)
         elseif index==1 then
         tabBtnItem:setPosition(320,G_VisibleSizeHeight-430)

         elseif index==2 then
         tabBtnItem:setPosition(530,G_VisibleSizeHeight-430)
         end
         if index==self.selectedTabIndex then
             tabBtnItem:setEnabled(false)
         end
         index=index+1
         tabBtnItem:setScale(1.05)
    end
end

function acJtczylDialog:tabClick(idx,isEffect)
    if isEffect==false then
    else
        PlayEffect(audioCfg.mouseClick)
    end
    for k,v in pairs(self.allTabs) do
        if v:getTag()==idx then
            v:setEnabled(false)
            self:getDataByIdx(idx+1)
            self.selectedTabIndex=idx
        else
            v:setEnabled(true)
        end
    end
    self:updateUI()
end

function acJtczylDialog:getDataByIdx(tabType)
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function acJtczylDialog:switchTab(tabType)
    self:updateUI()
end

function acJtczylDialog:dispose()
    spriteController:removePlist("public/acPdd.plist")
    spriteController:removeTexture("public/acPdd.png")
end
