-- 活动万能魔盒 acWnmhDialog
acWnmhDialog=commonDialog:new()

function acWnmhDialog:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    self.bgLayer = nil
    self.sid=1 -- 第几个品质
    self.selectItem={nil, nil, nil} -- 选中的需要复制的物品的index
    spriteController:addPlist("public/alienWeapon/alienWeaponImage.plist")
    spriteController:addTexture("public/alienWeapon/alienWeaponImage.pvr.ccz")
    return nc
end 

function acWnmhDialog:initTableView()
    local function realSwitchSubTab()
        self:initContent()
        self:updateUI()
    end
    acWnmhVoApi:requestInitData(realSwitchSubTab) -- 活动数据刷新
end

function acWnmhDialog:initContent()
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
    local sy = G_VisibleSizeHeight-120
    local version = vo.version
    local bannerStr = "boatImage/mainUi/activity/jblb/ac_jblb_bar4.jpg"
    local descBgStr = "acFzjk_img1.png"
    local lineSpStr = "acFzjk_img3.png"
    local descStr = getlocal("acWnmh_desc")
    local infoKey = "ac_wnmh_info"
    if version > 1 then
        bannerStr = "public/acWnmh/acWnmh_banner_v"..version..".jpg"
        descBgStr = "acWnmh_bannerTxtBg.png"
        lineSpStr = "acWnmh_decoration_v2.png"
        descStr = getlocal("acWnmh_desc_v"..version)
        infoKey = "ac_wnmh_info_v"..version.."_"
    end

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local topContentBg=LuaCCSprite:createWithFileName(bannerStr,function()end)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    topContentBg:setAnchorPoint(ccp(0.5,1))
    topContentBg:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-85))
    self.bgLayer:addChild(topContentBg,1)

    local lineBannerSp = CCSprite:createWithSpriteFrameName("acLuckyCard2018_title_line.png")
    lineBannerSp:setAnchorPoint(ccp(0.5,1))
    lineBannerSp:setScaleX(topContentBg:getContentSize().width/lineBannerSp:getContentSize().width)
    lineBannerSp:setPosition(G_VisibleSizeWidth*0.5,topContentBg:getPositionY() - topContentBg:getContentSize().height + 10)
    self.bgLayer:addChild(lineBannerSp,2)

    local topBgSize = topContentBg:getContentSize()

    -- 活动描述
    local descBg = LuaCCScale9Sprite:createWithSpriteFrameName(descBgStr,CCRect(250, 55, 1, 1),function()end)
    descBg:setContentSize(CCSizeMake(370,160))
    descBg:setAnchorPoint(ccp(1,1))
    descBg:setPosition(G_VisibleSizeWidth-50,G_VisibleSizeHeight-100)
    self.bgLayer:addChild(descBg, 3)
    if version == 4 then
        descBg:setOpacity(1)
        descBg:setPosition(G_VisibleSizeWidth,G_VisibleSizeHeight-120)
    end

    local descBgSize = descBg:getContentSize()

    -- i
    G_addInfoBtn(descBg, self.layerNum, ccp(descBgSize.width, descBgSize.height + 35), 5, infoKey, {anchorCcp=ccp(1, 1), childNum=5})

    -- 活动时间
    local timeStr = activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
    local titleLb = GetTTFLabel(timeStr, G_t4)
    titleLb:setAnchorPoint(ccp(0.5, 1))
    titleLb:setPosition(descBgSize.width*0.5-20, descBgSize.height+30)
    titleLb:setColor(G_ColorWhite)
    descBg:addChild(titleLb)
    -- 线
    -- local lineSp = CCSprite:createWithSpriteFrameName(lineSpStr)
    -- lineSp:setAnchorPoint(ccp(0.5, 0.5))
    -- lineSp:setScaleX(descBgSize.width/lineSp:getContentSize().width)
    -- lineSp:setPosition(descBgSize.width*0.5, descBgSize.height - 45)
    -- descBg:addChild(lineSp)

    local desTv, desLabel = G_LabelTableView(CCSizeMake(descBgSize.width - 20, 100), descStr, 22, kCCTextAlignmentLeft)
    descBg:addChild(desTv)
    desTv:setPosition(ccp(15, 5))
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    desTv:setMaxDisToBottomOrTop(100)
    -- 上面适配的条
    local topHeight = 0
    if version > 1 then

    else
        if G_VisibleSizeHeight/960 > 1 then
            topHeight = G_VisibleSizeHeight * (G_VisibleSizeHeight/960 - 1)/2
        end
        G_addScale9Sp(self.bgLayer, ccp(G_VisibleSizeWidth/2, lineBannerSp:getPositionY() - lineBannerSp:getContentSize().height + 5), "acWnmh_topAdjust.jpg", CCRect(10,10,1,1), CCSizeMake(613, topHeight), {layerNum=self.layerNum, anchorCcp=ccp(0.5, 1)})    
    end

    local cellH=sy - topBgSize.height - topHeight
    local len=1
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,25), nil, CCSizeMake(G_VisibleSizeWidth, cellH), callFun, callFun2, cellH, len)
end

function acWnmhDialog:tvHandler(cell,idx,cellH)
    local vo=acWnmhVoApi:getAcVo()
    local cfg=vo.acCfg
    local version = vo.version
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

    local contentBgStr = "public/acWnmh/acWnmh_centerBg.jpg"
    local addY = 30
    local addSpOpacity = 255
    local descLb1 = "acWnmh_titleStrFrame.png"
    local proBgStr, proStr = "acWnmh_proBg.png","acWnmh_pro.png"
    local proBtn = "acWnmh_proBtn.png"
    local sx = 120
    local sy = 0
    local addX = 0
    local addDescStr = getlocal("ac_wnmh_lb_1")
    local fortunateLbKey = "ac_wnmh_lb_2"
    local gemDescLbKey = "ac_wnmh_lb_3"
    
    if version > 1 then
        contentBgStr = "public/acWnmh/acWnmh_centerBg_v"..version..".jpg"
        addX = 5
        addY = 190
        addSpOpacity = 0
        descLb1 = "acWnmh_titleStrFrame_v"..version..".png"
        proBgStr, proStr = "acWnmh_proBg_v"..version..".png","acWnmh_pro_v"..version..".png"
        proBtn = "acWnmh_proBtn_v"..version..".png"
        sx = 137
        sy = 40
        addDescStr = getlocal("ac_wnmh_lb_1_v"..version.."")
        fortunateLbKey = "ac_wnmh_lb_2_v"..version..""
        gemDescLbKey = "ac_wnmh_lb_3_v"..version..""
    end
    -- 底下的背景
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local contentBg =CCSprite:create(contentBgStr)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    contentBg:setAnchorPoint(ccp(0.5,1))
    contentBg:setPosition(G_VisibleSizeWidth/2, cellH)
    cell:addChild(contentBg, 1)

    -- 按钮
    local btnW=(contentBg:getContentSize().width - 260)/#cfg.groupList -- 如果改了按钮数量的话可以直接改260这个值
    local btnH=60
    for k,v in pairs(cfg.groupList) do
        local groupCfg = cfg.groupList[k]

        local btnPic="acWnmh_box_unselect_"..groupCfg.quality..".png" -- 按钮未选中
        if version >= 2 then
            btnPic="acWnmh_box_unselect_"..groupCfg.quality.."_v"..version..".png"
        end
        if self.sid==k then
            btnPic="acWnmh_box_selected_"..groupCfg.quality..".png" -- 按钮选中
            if version >= 2 then
                btnPic="acWnmh_box_selected_"..groupCfg.quality.."_v"..version..".png"
            end
        end

        local btn=LuaCCScale9Sprite:createWithSpriteFrameName(btnPic,CCRect(48,1,1,1),btnHandler)
        btn:setAnchorPoint(ccp(0,1))
        btn:setPosition(ccp(sx+(k-1)*(btnW + 10), contentBg:getContentSize().height - sy))
        btn:setTag(k)
        btn:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
        contentBg:addChild(btn, 5)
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
                acWnmhVoApi:showRewardSelectDialog(self.layerNum + 1, self.sid, selectCallBack)
            end
            if vo.version and vo.version == 1 and medalVoApi:isOpenMedal() == 1 and medalVoApi:checkIfHadData() == false then
                medalVoApi:getInitData(realInitSuccess,realInitSuccess)
            else
                realInitSuccess()
            end

        end
    end
    -- 加号
    local itemSelectBtn = G_addSp(contentBg, ccp(contentBg:getContentSize().width*0.5 - addX, contentBg:getContentSize().height*0.5 + addY), "acWnmh_itemAddIcon.png", {layerNum=self.layerNum, touchNum=1, callFun=nilFunc, anchorCcp=ccp(0.5, 0.5), childNum=1, opacity=addSpOpacity})
    
    -- 加号的点击区域
    local addIconTouch = G_addScale9Sp(contentBg, ccp(itemSelectBtn:getPositionX(), itemSelectBtn:getPositionY()), "BlackAlphaBg.png", CCRect(10,10,1,1), CCSizeMake(150, 150), {layerNum=self.layerNum, touchNum=4, callFun=selectItemHandler, anchorCcp=ccp(0.5, 0.5), tag=1000, opacity=0,childNum=2} )
    -- 刷新加号上面的道具图标
    if self.selectItem[self.sid] ~= nil then
        local tmpItem = FormatItem(copyRewardList[self.selectItem[self.sid]].needProp)[1]
        if vo.version and vo.version == 2 then -- 异星武器（配置2）
            local weaponIcon = alienWeaponVoApi:getWeaponIcon(tmpItem.key, nil,true,nil,false)
            if weaponIcon then
                weaponIcon:setTouchPriority(((-(self.layerNum-1)*20-3)))
                weaponIcon:setAnchorPoint(ccp(0.5,0.5))
                weaponIcon:setPosition(G_getW(itemSelectBtn)/2, G_getH(itemSelectBtn)/2)
                weaponIcon:setScale(100/G_getW(weaponIcon))
                itemSelectBtn:addChild(weaponIcon)
            end
        elseif vo.version and vo.version == 4 then
            local tacIcon = tacticalVoApi:getChipFragmentIconById(tmpItem.key)
            if tacIcon then
                tacIcon:setTouchPriority(((-(self.layerNum-1)*20-3)))
                tacIcon:setAnchorPoint(ccp(0.5,0.5))
                tacIcon:setPosition(G_getW(itemSelectBtn)/2, G_getH(itemSelectBtn)/2-50)
                tacIcon:setScale(100/G_getW(tacIcon))
                itemSelectBtn:addChild(tacIcon)
            end
        else -- 徽章（配置1）
            --徽章图标下面的框
            local posBox = LuaCCSprite:createWithSpriteFrameName("medal_pos_box.png",nilFunc)
            posBox:setAnchorPoint(ccp(0.5,0.5))
            posBox:setPosition(G_getW(itemSelectBtn)/2, G_getH(itemSelectBtn)/2)
            posBox:setTouchPriority(-(self.layerNum-1)*20-2)

            local icon,iconScale = G_getItemIcon(tmpItem,100,false,self.layerNum,nil,nil,nil,nil) -- 徽章图标
            icon:setTouchPriority(-(self.layerNum-1)*20-3)
            icon:setAnchorPoint(ccp(0.5, 0.5))
            icon:setPosition(posBox:getContentSize().width/2, posBox:getContentSize().height/2)
            posBox:addChild(icon, 1)

            --位置图标
            local medalCfg = medalVoApi:getMedalCfgByType(tmpItem.key)
            local posIcon = CCSprite:createWithSpriteFrameName("medal_pos_"..medalCfg.part..".png")
            if posIcon then
                posIcon:setAnchorPoint(ccp(0,1))
                posIcon:setPosition(10,posBox:getContentSize().height * 0.9)
                posBox:addChild(posIcon, 2)
            end
        
            itemSelectBtn:addChild(posBox)
        end
    end

    -- 加号下面的描述
    local lbPos = ccp(contentBg:getContentSize().width*0.5, itemSelectBtn:getPositionY() - 85)
    if version == 4 then
        lbPos = ccp(contentBg:getContentSize().width*0.5, itemSelectBtn:getPositionY() - 185)
    end
    local addDescLb = G_addWrapLb(contentBg, lbPos, addDescStr, G_getLS(20,16), 300, {anchorCcp=ccp(0.5, 0.5), fColor=G_ColorWhite, lbType="center",childNum=4})
    local rect = CCRect(20,17,1,1)
    local lbBgSize = CCSizeMake(addDescLb:getContentSize().width + 20, addDescLb:getContentSize().height + 10)
    if version == 4 then
        rect = CCRect(170,24,1,1)
        lbBgSize = CCSizeMake(addDescLb:getContentSize().width+180, addDescLb:getContentSize().height + 30)
    end
    local strBgSp = G_addScale9Sp(contentBg, lbPos, descLb1, rect, lbBgSize, {anchorCcp=ccp(0.5, 0.5),childNum=3} )

    if addDescLb:getContentSize().height > 25 then
        addDescLb:setPositionY(lbPos.y-10)
    end

    -- 钻石上面的描述
    local tmpReward = copyRewardList[1]
    local gemDescLb = G_addWrapLb(cell, ccp(G_VisibleSizeWidth/2, 85), getlocal(gemDescLbKey,{tmpReward.randomNums[1], tmpReward.randomNums[2], curGroupCfg.luckyExtraNums}), fontSize, G_VisibleSizeWidth - 40, {anchorCcp=ccp(0.5, 0), fColor=G_ColorWhite, lbType="center"})

    -- 幸运值进度条
    local proBar = AddProgramTimer(cell,ccp(G_VisibleSizeWidth/2 + 10 ,gemDescLb:getPositionY() + gemDescLb:getContentSize().height + 20),11,12,nil,proBgStr, proStr,13,1,1)
    local per = curFortunateValue/tonumber(curGroupCfg.luckyNeed) * 100
    local timerSpriteLv = cell:getChildByTag(11)
    timerSpriteLv=tolua.cast(timerSpriteLv,"CCProgressTimer")
    local minPercentage = math.min(per,100)
    timerSpriteLv:setPercentage(minPercentage)

    --进度条上的按钮
    G_addSp(cell, ccp(proBar:getPositionX() - proBar:getContentSize().width/2 + proBar:getContentSize().width * (minPercentage/100), proBar:getPositionY()), proBtn, {anchorCcp=ccp(0.5, 0.5), childNum=5})

    -- 幸运值
    local fontSize1 = G_getLS(16,14)
    local fortunateLb = G_addWrapLb(cell, ccp(proBar:getPositionX() - proBar:getContentSize().width/2 - 15, proBar:getPositionY()), getlocal(fortunateLbKey, {curFortunateValue}), fontSize1, 100, {anchorCcp=ccp(1, 0.5), fColor=G_ColorWhite, lbType="center"})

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
                local tipStr = getlocal("ac_wnxp_select_title_v3")
                if version > 1 then
                    tipStr = getlocal("ac_wnmh_lb_7_v"..version)
                end
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tipStr,30)
                do return end
            end
            local function callFun()
                acWnmhVoApi:exchangeItem(self.sid, self.selectItem[self.sid], requestCallBack)
            end
            if isFree then
                callFun()
            else
                if version > 1 then
                    G_checkGem(curGroupCfg.cost,getlocal("ac_wnmh_lb_6_v"..version,{curGroupCfg.cost}),self.layerNum,callFun)
                else
                    G_checkGem(curGroupCfg.cost,getlocal("ac_wnmh_lb_6",{curGroupCfg.cost}),self.layerNum,callFun)
                end
            end

        end
    end

    -- 复制按钮
    local btnLb = getlocal("activity_openyear_fd_open")
    if isFree then
        btnLb = getlocal("daily_lotto_tip_2")
    end
    local btnItem1=GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",buyTouch,nil,btnLb,20)
    btnItem1:setAnchorPoint(ccp(0.5,0))
    btnItem1:setEnabled(not(isGetLimitTime))

    local btn1=CCMenu:createWithItem(btnItem1)
    btn1:setTouchPriority(-(self.layerNum-1)*20-5)
    btn1:setPosition(ccp(G_VisibleSizeWidth/2, -5))
    cell:addChild(btn1, 5)

    G_addWrapLb(cell, ccp(G_VisibleSizeWidth/2 + 110, 25), getlocal("ac_wnmh_lb_7", {math.max(0, curGroupCfg.limit - hasCopyTimes)}), fontSize1, G_VisibleSizeWidth/2 - 120, {anchorCcp=ccp(0, 0.5), lbType="left"})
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

function acWnmhDialog:updateUI()
    if self.tv then
        self.tv:reloadData()
    end
end

function acWnmhDialog:dispose()
    spriteController:removePlist("public/alienWeapon/alienWeaponImage.plist")
    spriteController:removeTexture("public/alienWeapon/alienWeaponImage.pvr.ccz")
    self.sid = nil
    self.selectItem = nil
    self.tv = nil

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    
end
