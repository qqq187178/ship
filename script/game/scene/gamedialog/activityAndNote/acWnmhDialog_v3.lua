-- 活动万能魔盒（配置3）
acWnmhDialog_v3=commonDialog:new()

function acWnmhDialog_v3:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    self.bgLayer = nil
    self.sid=1 -- 第几个品质
    self.selectItem={nil, nil, nil} -- 选中的需要复制的物品的index

    return nc
end 

function acWnmhDialog_v3:initTableView()
    local function realSwitchSubTab()
        self:initContent()
        self:updateUI()
    end
    acWnmhVoApi:requestInitData(realSwitchSubTab) -- 活动数据刷新
end

function acWnmhDialog_v3:initContent()
    if self.bgLayer == nil then
        do return end
    end
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local bottomBg = CCSprite:create("public/allianceDomain/aD_contentBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bottomBg:setAnchorPoint(ccp(0.5, 0))
    bottomBg:setPosition(ccp(G_VisibleSizeWidth/ 2, 12))
    if G_isIphoneX()==true then
        bottomBg:setScaleY(2)
    elseif G_isIphone5()==true then
        bottomBg:setScaleY(1.5)
    end
    self.bgLayer:addChild(bottomBg, 1)

    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    local vo=acWnmhVoApi:getAcVo()
    local cfg=vo.acCfg
    local sy = G_VisibleSizeHeight-80
    local bannerStr = "public/acWnmh/acWnmh_banner_v3.jpg"
    local descStr = getlocal("acWnmh_desc_v3")
    local infoKey = "ac_wnmh_info_v3_"

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local topContentBg=LuaCCSprite:createWithFileName(bannerStr,function()end)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    topContentBg:setAnchorPoint(ccp(0.5,1))
    topContentBg:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-85))
    self.bgLayer:addChild(topContentBg,1)

    local topBgSize = topContentBg:getContentSize()

    -- i
    G_addInfoBtn(topContentBg, self.layerNum, ccp(topBgSize.width - 5, topBgSize.height - 10), 5, infoKey, {anchorCcp=ccp(1, 1), childNum=5})

    -- 活动时间
    local timeStr = activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
    local titleLb = GetTTFLabel(timeStr, 20)
    titleLb:setAnchorPoint(ccp(0.5, 1))
    titleLb:setPosition(topBgSize.width*0.67, topBgSize.height-30)
    topContentBg:addChild(titleLb)

    -- 活动描述
    local descTvWidth = 350
    local desTv, desLabel = G_LabelTableView(CCSizeMake(descTvWidth, 125), descStr, 22, kCCTextAlignmentLeft)
    topContentBg:addChild(desTv)
    desTv:setPosition(ccp(titleLb:getPositionX() - (descTvWidth/2), 20))
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    desTv:setMaxDisToBottomOrTop(100)
    -- 上面适配的条
    local topHeight = 0

    local cellH=sy - topBgSize.height - topHeight
    local len=1
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0, 0), nil, CCSizeMake(G_VisibleSizeWidth, cellH), callFun, callFun2, cellH, len)
end

function acWnmhDialog_v3:tvHandler(cell,idx,cellH)
    local vo=acWnmhVoApi:getAcVo()
    local cfg=vo.acCfg
    local function btnHandler(a,b,tag)
        self.sid = tag
        -- self.selectItem = nil
        self:updateUI()
    end
    local function nilFunc()
    end
    local fontSize = G_getLS(20,18)

    local curGroupCfg = cfg.groupList[self.sid]
    local curGroupData = vo.g[self.sid]

    local hasCopyTimes = curGroupData[1] -- 复制次数
    local curFortunateValue = curGroupData[2] -- 当前幸运值
    local lastFreeTime = curGroupData[3] -- 上次免费复制时间

    local isFree = acWnmhVoApi:isFreeCost(self.sid)     -- 是否免费
    local isGetLimitTime = acWnmhVoApi:isGotMaxTime(self.sid) -- 复制次数是否达到最大
    local isGemEnough = (playerVoApi:getGems() >= curGroupCfg.cost)
    local copyRewardList = cfg.copyRewardList[self.sid] -- 可以复制的徽章配置

    local contentBgStr = "public/acWnmh/acWnmh_centerBg_v3.jpg"
    local addY = 30
    local addSpOpacity = 255
    local descLb1 = "acWnmh_titleStrFrame_v3.png"
    local proBgStr, proStr = "acWnmh_proBg_v3.png","acWnmh_pro_v3.png"
    local proBtn = "acWnmh_proBtn_v3.png"
    local sx = 120
    local sy = 0
    local addX = 0
    local addDescStr = getlocal("ac_wnmh_lb_1_v3")
    local fortunateLbKey = "ac_wnmh_lb_2_v3"
    local gemDescLbKey = "ac_wnmh_lb_3_v3"
    
    -- 底下的背景
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local contentBg =CCSprite:create(contentBgStr)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    contentBg:setAnchorPoint(ccp(0.5,1))
    local bgPosY = cellH + 70
    if G_SH > 960 then
        bgPosY = cellH
    end
    contentBg:setPosition(G_VisibleSizeWidth/2, bgPosY)
    cell:addChild(contentBg, 1)

    -- 下面适配的条
    local botHeight = math.max(0, cellH - G_getH(contentBg))
    G_addScale9Sp(self.bgLayer, ccp(G_SW/2, 0), "acWnmh_botAdjust.png", CCRect(13,105,1,1), CCSizeMake(G_SW, botHeight), {layerNum=self.layerNum, anchorCcp=ccp(0.5, 0)}) 

    -- 按钮
    local btnW=(contentBg:getContentSize().width - 260)/#cfg.groupList -- 如果改了按钮数量的话可以直接改260这个值
    local btnH=60
    local btnSy = 0
    local btnSx = 0
    local tabBtnPosTb = {ccp(G_SW/2 - 100 + btnSx, 280 + btnSy), ccp(G_SW/2 + 100 + btnSx, 280 + btnSy)}
    for k,v in pairs(cfg.groupList) do
        local groupCfg = cfg.groupList[k]

        local btnPic="acWnmh_box_unselect_"..groupCfg.quality.."_v3.png" -- 按钮未选中
        if self.sid==k then
            btnPic="acWnmh_box_selected_"..groupCfg.quality.."_v3.png" -- 按钮选中
        end

        local btn=LuaCCScale9Sprite:createWithSpriteFrameName(btnPic,CCRect(48,1,1,1),btnHandler)
        btn:setAnchorPoint(ccp(0.5,1))
        btn:setPosition(tabBtnPosTb[k])
        btn:setTag(k)
        btn:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
        cell:addChild(btn, 5)
    end

    -- 选择物品的按钮
    local function selectItemHandler(a,b,tag)
        if tag == 1000 then
            -- 选择物品后的回调
            local function selectCallBack(itemData)
                self.selectItem[self.sid] = itemData
                self:updateUI()
            end
            
            local function realInitSuccess()
                if self:checkCanRefresh() == true then
                    acWnmhVoApi:showRewardSelectDialog(self.layerNum + 1, self.sid, selectCallBack)
                end
            end
            if base.ifAccessoryOpen==1 then
                accessoryVoApi:refreshData(realInitSuccess)
            else
                realInitSuccess()
            end
        end
    end
    -- 加号
    local bgStr = "acWnmh_itemBg_"..curGroupCfg.quality..".png"
    local touchPos = ccp(G_getW(contentBg)*0.5 - addX, G_getH(contentBg) - 327)
    local itemSelectBtn = G_addSp(contentBg, touchPos, bgStr, {layerNum=self.layerNum, touchNum=4, callFun=selectItemHandler, anchorCcp=ccp(0.5, 0.5), tag=1000, childNum=2})
    
    -- 刷新加号上面的道具图标
    if self.selectItem[self.sid] ~= nil then
        local tmpItem = FormatItem(copyRewardList[self.selectItem[self.sid]].needPropShow)[1]
        local accessoryIcon, iconScale = G_getItemIcon(tmpItem,100,true,self.layerNum)
        if accessoryIcon then
            accessoryIcon:setTouchPriority(((-(self.layerNum-1)*20-3)))
            accessoryIcon:setAnchorPoint(ccp(0.5, 0.5))
            accessoryIcon:setPosition(ccp(G_getW(itemSelectBtn)/2, G_getH(itemSelectBtn)/2))
            itemSelectBtn:addChild(accessoryIcon)
        end
    end

    -- 加号下面的描述
    local lbPos = ccp(G_getW(contentBg)*0.5, G_getH(contentBg) - 440)
    local addDescLb = G_addWrapLb(contentBg, lbPos, addDescStr, 20, 300, {anchorCcp=ccp(0.5, 0.5), fColor=G_ColorWhite, lbType="center",childNum=4})
    local strBgSp = G_addScale9Sp(contentBg, lbPos, descLb1, CCRect(10,10,1,1), CCSizeMake(addDescLb:getContentSize().width + 20, addDescLb:getContentSize().height + 10), {anchorCcp=ccp(0.5, 0.5),childNum=3} )

    -- 钻石上面的描述
    local tmpReward = copyRewardList[1]
    local gemDescLb = G_addWrapLb(cell, ccp(G_VisibleSizeWidth/2, 10), getlocal(gemDescLbKey,{tmpReward.randomNums[1], tmpReward.randomNums[2], curGroupCfg.luckyExtraNums}), fontSize, G_VisibleSizeWidth - 40, {anchorCcp=ccp(0.5, 0), fColor=G_ColorWhite, lbType="center"})

    -- 幸运值进度条
    local proBar = AddProgramTimer(contentBg,ccp(G_getW(contentBg)*0.5, G_getH(contentBg)-140),11,12,nil,proBgStr, proStr,13,1,1)
    local per = curFortunateValue/tonumber(curGroupCfg.luckyNeed) * 100
    local timerSpriteLv = contentBg:getChildByTag(11)
    timerSpriteLv=tolua.cast(timerSpriteLv,"CCProgressTimer")
    local minPercentage = math.min(per,100)
    timerSpriteLv:setPercentage(minPercentage)

    --进度条上的按钮
    G_addSp(contentBg, ccp(proBar:getPositionX() - proBar:getContentSize().width/2 + proBar:getContentSize().width * (minPercentage/100) - 5, proBar:getPositionY()), proBtn, {anchorCcp=ccp(0, 0.5), childNum=5})

    -- 幸运值
    local fontSize1 = G_getLS(16,14)
    local fortunateLb = G_addWrapLb(contentBg, ccp(proBar:getPositionX(), proBar:getPositionY() + G_getH(proBar)/2 + 10), getlocal(fortunateLbKey, {curFortunateValue}), fontSize1, 100, {anchorCcp=ccp(0.5, 0), fColor=G_ColorWhite, lbType="center"})

    -- 复制
    local function buyTouch()

        if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            local function requestCallBack()
                if not(isFree) then
                    playerVoApi:setGems(playerVoApi:getGems()-curGroupCfg.cost)
                end
                self:updateUI()
            end

            if self.selectItem[self.sid] == nil then
                local tipStr = getlocal("ac_wnmh_lb_7_v3")
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tipStr,30)
                do return end
            end
            local function callFun()
                acWnmhVoApi:exchangeItem(self.sid, self.selectItem[self.sid], requestCallBack)
            end
            if isFree then
                callFun()
            else
                G_checkGem(curGroupCfg.cost,getlocal("ac_wnmh_lb_6_v2",{curGroupCfg.cost}),self.layerNum,callFun)
            end

        end
    end

    -- 复制按钮
    local btnLb = getlocal("activity_openyear_fd_open")
    if isFree then
        btnLb = getlocal("daily_lotto_tip_2")
    end
    local btnItem1=GetButtonItem("acWnmh_drawBtn.png","acWnmh_drawBtn_down.png","acWnmh_drawBtn_down.png",buyTouch,nil,btnLb,20,11)
    btnItem1:setAnchorPoint(ccp(0.5,0))
    btnItem1:setEnabled(not(isGetLimitTime))

    local btn1=CCMenu:createWithItem(btnItem1)
    btn1:setTouchPriority(-(self.layerNum-1)*20-5)
    btn1:setPosition(ccp(G_VisibleSizeWidth/2, gemDescLb:getPositionY() + G_getH(gemDescLb) + 5))
    cell:addChild(btn1, 5)

    local btnLabel=tolua.cast(btnItem1:getChildByTag(11),"CCLabelTTF")
    btnLabel:setColor(ccc3(24, 37, 42))

    G_addWrapLb(cell, ccp(G_VisibleSizeWidth/2 + 135, btn1:getPositionY() + G_getH(btnItem1)/2), getlocal("ac_wnmh_lb_7", {math.max(0, curGroupCfg.limit - hasCopyTimes)}), fontSize1, G_VisibleSizeWidth/2 - 140, {anchorCcp=ccp(0, 0.5), lbType="left"})
    -- 价格
    local costStr = GetTTFLabel(curGroupCfg.cost,fontSize)
    costStr:setAnchorPoint(ccp(0, 0.5))
    costStr:setPosition(btnItem1:getContentSize().width/2 + 5, btnItem1:getContentSize().height + 15)
    local costStrColor = G_notOwnedColor
    if isGemEnough then
        costStrColor = G_ownedColor
    end
    costStr:setColor(G_ownedColor) -- 价格颜色
    costStr:setVisible(not(isFree))
    btnItem1:addChild(costStr,1)


    -- 钻石图标
    local goldIcon = CCSprite:createWithSpriteFrameName("IconGold.png")
    goldIcon:setScale(1.2)
    goldIcon:setAnchorPoint(ccp(1, 0.5))
    goldIcon:setPosition(btnItem1:getContentSize().width/2, costStr:getPositionY())
    goldIcon:setVisible(not(isFree))
    btnItem1:addChild(goldIcon,2)

end

function acWnmhDialog_v3:updateUI()
    if self.tv then
        self.tv:reloadData()
    end
end

function acWnmhDialog_v3:dispose()
    self.sid = nil
    self.selectItem = nil
    self.tv = nil

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    
end
