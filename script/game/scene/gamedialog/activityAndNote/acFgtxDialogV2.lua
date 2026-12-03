--副官特训第二个版本
acFgtxDialogV2=commonDialog:new()

function acFgtxDialogV2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)

    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/heroMinister.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/heroMinisterIcon2.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/heroMinisterIcon3.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/heroMinisterIcon4.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/heroMinisterIcon5.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/heroMinisterIcon6.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/heroministerEff1.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/heroministerEff2.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/heroministerEff3.plist")
  
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    return nc
end 

function acFgtxDialogV2:initTableView()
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

function acFgtxDialogV2:initTitle()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    local vo=acFgtxVoApi:getAcVo()
    local cfg=vo.acCfg

    -- 顶上的banner
    local bkg = G_addSp_noPlist(self.bgLayer, "public/ac_fgtxBkg_v2.jpg", ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight - 80), {anchorCcp=ccp(0.5,1), childNum=8, layerNum=self.layerNum, touchNum=3})
    local bkgW=bkg:getContentSize().width
    local bkgH=bkg:getContentSize().height

    -- 活动时间下面的背景
    local topBg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg2.png",CCRect(10, 10, 1, 40),function()end)
    topBg:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    topBg:setAnchorPoint(ccp(0,1))
    topBg:setContentSize(CCSizeMake(bkgW, 60))
    topBg:setPosition(ccp(0, bkgH))

    -- 活动时间
    local acLabel = GetTTFLabel(getlocal("activity_timeLabel"),25)
	acLabel:setAnchorPoint(ccp(0.5, 1))
	acLabel:setColor(G_ColorWhite)
	acLabel:setPosition(bkgW/2, topBg:getContentSize().height - 5)
    topBg:addChild(acLabel)

    local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
	local timeLabel=GetTTFLabel(timeStr,25)
    timeLabel:setAnchorPoint(ccp(0.5,0))
    timeLabel:setColor(G_ColorWhite)
	timeLabel:setPosition(ccp(bkgW/2, 0))
    topBg:addChild(timeLabel)
    
    -- i
    G_addInfoBtn(topBg, self.layerNum, ccp(topBg:getContentSize().width - 30, topBg:getContentSize().height/2), 3, "ac_fgtx_v2_info",{touchNum=5, scale=1})

    bkg:addChild(topBg)

    -- banner右下角的特训证书图标
    local function showItem()
        local r={fgtx_v2={{fgtx=vo.score,index=1}}}
        local item=FormatItem(r)[1]
        item.iconbg="blueBg.png"
        propInfoDialog:create(sceneGame,item,self.layerNum+1)
    end
    G_addSp(bkg, ccp(bkgW-60,25), "ac_fgtx_zs_v2.png", {scale=0.5, anchorCcp=ccp(1,0.5), layerNum=self.layerNum, callFun=showItem})
    self.hasLb=G_addLb(bkg, ccp(bkgW-55, 25), "x"..vo.score, 25, {anchorCcp=ccp(0,0.5)})

    -- banner上展示的奖励宝箱信息
    self.tvW=G_VisibleSizeWidth
    self.tvH = bkg:getPositionY()-60


    local cellH=self.tvH
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,0), nil, CCSizeMake(self.tvW, self.tvH-20), callFun, callFun2, cellH, 1)

end

function acFgtxDialogV2:tvHandler(cell,idx,cellH)
    local vo = acFgtxVoApi:getAcVo()
    local bkg1 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end);
    bkg1:setTouchPriority(-(self.layerNum-1)*20-2)
    bkg1:setContentSize(CCSizeMake(631, 237))
    bkg1:setOpacity(0)
    bkg1:setAnchorPoint(ccp(0.5,1))
    bkg1:setPosition(G_VisibleSizeWidth*0.5, self.tvH)
    self.bgLayer:addChild(bkg1, 8)
    local bkg1W=bkg1:getContentSize().width
    local bkg1H=bkg1:getContentSize().height

    -- 进度条
    local proX=55
    local proY=bkg1H-150
    for k = 1, 2 do
        local loadingProgress = CCProgressTimer:create(CCSprite:createWithSpriteFrameName("ac_fgtx_pro_v2.png"));
        loadingProgress:setType(kCCProgressTimerTypeBar);
        loadingProgress:setMidpoint(ccp(0,0));
        loadingProgress:setBarChangeRate(ccp(1,0));
        loadingProgress:setAnchorPoint(ccp(0,0.5));
        loadingProgress:setPercentage(vo.drawNum/4*100);
        loadingProgress:setPosition(proX + (k - 1) * 257, proY);
        self["pro"..k] = loadingProgress
        bkg1:addChild(loadingProgress,2)
    
        local loadingBg = CCSprite:createWithSpriteFrameName("ac_fgtx_proBkg_v2.png");
        loadingBg:setAnchorPoint(ccp(0,0.5));
        loadingBg:setPosition(proX + (k - 1) * 257, proY);
        bkg1:addChild(loadingBg,1);
    end

    --进度值展示
    if vo.drawNum/4 <= 0.5 then
        self.pro1:setPercentage(vo.drawNum/4 * 2 * 100)
        self.pro2:setPercentage(0)
    else
        self.pro1:setPercentage(100)
        self.pro2:setPercentage((vo.drawNum/4 - 0.5) * 2 * 100)
    end

    local function showRewardFun(tag)
        G_showReward_new(self.layerNum+1, CCSizeMake(600, 500), nil, nil, {}, {vo.acCfg.rewardList[tag].r}, getlocal("ac_jjhd_award"))
    end
    local function drawFun(tag)
        local function realSwitchSubTab(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.fgtx then
                acFgtxVoApi:updateData(sData.data.fgtx)
                heroMinisterVoApi:getInitData()
                FormatItem2(sData.data.fgtx.reward, true, true)
                self:updateUI()
                G_dadian2("ac_fgtx_draw1_"..tag)
            end
        end
        socketHelper:fgtx_reward(realSwitchSubTab)
    end

    for i=1, #vo.acCfg.rewardList do -- 宝箱展示
        local need=vo.acCfg.rewardList[i].need
        local bx = 15 + (i - 1) * 120
        local proY
        if i%2 == 0 then
            proY = bkg1H / 5
        else
            proY = bkg1H / 2
        end
        local boxY = proY + 70

        local fColor=nil

        local boxDecorationPic = "ac_fgtx_bottom_box_v2_"..i..".png"
        local boxPic="ac_fgtx_box"..i..".png"
        if vo.drawNum<i then
            if vo.score>=need and vo.drawNum+1==i then
                fColor=G_ColorEquipGreen
                G_addBtn(bkg1, self.layerNum, ccp(bx, boxY), "", boxPic, boxPic, drawFun, {scale=100/150, anchorCcp=ccp(0,0.5), tag=i, childNum=5, touchNum=4})
            else
                if vo.drawNum+1==i then
                    fColor=G_ColorWhite
                end
                G_addBtn(bkg1, self.layerNum, ccp(bx, boxY), "", boxPic, boxPic, showRewardFun, {scale=100/150, anchorCcp=ccp(0,0.5), tag=i, childNum=5, touchNum=4})
            end
        else
            fColor=G_ColorWhite
            local btn=G_addBtn(bkg1, self.layerNum, ccp(bx, boxY), "", boxPic, boxPic, showRewardFun, {scale=100/150, anchorCcp=ccp(0,0.5), tag=i, childNum=5, touchNum=4})
            btn:setEnabled(false)
            local btn2=G_addBtn(bkg1, self.layerNum, ccp(bx, boxY), "", boxPic, boxPic, showRewardFun, {scale=100/150, anchorCcp=ccp(0,0.5), tag=i, childNum=6, touchNum=4})
            btn2:setOpacity(1)
        end

        local function showItem()
            local r={fgtx_v2={{fgtx=need,index=1}}}
            local item=FormatItem(r)[1]
            item.iconbg="blueBg.png"
            propInfoDialog:create(sceneGame,item,self.layerNum+1)
        end
        G_addSp(bkg1, ccp(bx,proY - 20), boxDecorationPic, {anchorCcp=ccp(0, 0), layerNum=self.layerNum, childNum=5}) -- 宝箱下边的底座
        G_addSp(bkg1, ccp(bx + 56, proY - 30), "ac_fgtx_zs_v2.png", {scale=0.5, anchorCcp=ccp(1,0.5), layerNum=self.layerNum, callFun=showItem}) -- 需要物品图标
        G_addLb(bkg1, ccp(bx + 58, proY - 30), "x"..need, 22, {fColor=fColor, anchorCcp=ccp(0,0.5)}) -- 需要数量
    end

    -- item
    local sy = self.tvH - bkg1H - 30
    local len2=#vo.acCfg.taskList
    local cellH2=130
    local function callFun(cell,idx,cellH)
        self:tvHandler2(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv2 = G_addTv(cell, ccp(0,40), self.layerNum, CCSizeMake(self.tvW, sy), callFun, callFun2, cellH2, len2)
end

function acFgtxDialogV2:tvHandler2(cell,idx,cellH)
    local vo = acFgtxVoApi:getAcVo()
    local taskTb=acFgtxVoApi:getTaskInfo()[idx+1]
    local cfg=taskTb.cfg
    local info=taskTb.info
    local bkg=G_addScale9Sp(cell, ccp(self.tvW*0.5, cellH), "ac_fgtx_bkg.png", CCRect(50, 70, 1, 1), CCSizeMake(self.tvW - 20, 120), {anchorCcp=ccp(0.5,1)} )
    local bkgW=bkg:getContentSize().width
    local bkgH=bkg:getContentSize().height

    -- 任务名下面的背景
    G_addSp(bkg, ccp(0,cellH-15), "ac_fgtx_txtBg_v2.png", {anchorCcp=ccp(0,1), layerNum=self.layerNum})

    -- 任务名
    local taskName=getlocal("ac_fgtx_task_"..cfg.type, {info[1], cfg.value})
    G_addLb(bkg, ccp(5,cellH-20), taskName, G_getLS(22,18), {anchorCcp=ccp(0,1)})

    local function showItem()
        local r={fgtx_v2={{fgtx=vo.score,index=1}}}
        local item=FormatItem(r)[1]
        item.iconbg="blueBg.png"
        propInfoDialog:create(sceneGame,item,self.layerNum+1)
    end
    G_addSp(bkg, ccp(70,15), "ac_fgtx_cardDecoration_v2.png", {scale=1, anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum})
    G_addSp(bkg, ccp(70,50), "ac_fgtx_zs_v2.png", {scale=1, anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, callFun=showItem})
    G_addLb(bkg, ccp(80,20), "x"..cfg.scores, 22, {anchorCcp=ccp(0,0.5)})

    local rd=FormatItem(cfg.r, nil, true)
    local itemW1=70
    local midW1=10
    local sx=180

    for k,v in pairs(rd) do
        local icon,iconScale
        local function checkTvScroll()
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                return true
            else
                return false
            end
        end
        icon,iconScale=G_getItemIcon(v,itemW1,true,self.layerNum,checkTvScroll)
        icon:setTouchPriority(-(self.layerNum-1)*20-2)
        icon:setAnchorPoint(ccp(0.5,0))
        icon:setPosition(ccp(sx+(k-1)*(itemW1+midW1),8))
        bkg:addChild(icon)
        local numLb=GetTTFLabel("x"..FormatNumber(v.num),22/iconScale)
        numLb:setAnchorPoint(ccp(1,0))
        numLb:setTag(88)
        numLb:setPosition(icon:getContentSize().width-5,5)
        icon:addChild(numLb)

        if v.type ~= "minister" then
            G_showPropDetail2(v.key,icon,nil,nil,self.layerNum,88,0)
        end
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
        if cfg.type == "ms" then -- 任意内政官或技能升级一次
            G_goToDialog("ms_minister", self.layerNum+1, true)
        else
            G_goToDialog(cfg.type, self.layerNum+1, true)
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

function acFgtxDialogV2:tick()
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

function acFgtxDialogV2:updateUI()
    local vo = acFgtxVoApi:getAcVo()
    if self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)

        self.hasLb:setString("x"..vo.score)
        --刷新内政官相关的道具的数据
        heroMinisterVoApi:getInitData()
    end
end

function acFgtxDialogV2:dispose()
    
end
