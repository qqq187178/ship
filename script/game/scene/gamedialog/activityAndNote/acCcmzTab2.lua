acCcmzTab2=commonDialog:new()

function acCcmzTab2:new(layerNum)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.layerNum=layerNum
    return nc
end

function acCcmzTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self:initTableView()
    return self.bgLayer
end

function acCcmzTab2:updateUI()
    if G_checkCanRrefreshAfterRequest(self, {layerType = "CCLayer"}) == false then
        return
    end
    self:refresh()
end

-- 设置对话框里的tableView
function acCcmzTab2:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    self.vo = acCcmzVoApi:getAcVo()

    local banner = G_addSp(self.bgLayer, ccp(G_SW/2,G_SH-79), "ac_ccmz_zl_banner.png", {anchorCcp=ccp(0.5,1)})
    self.banner = banner
    
    local bpInfo = acCcmzVoApi:getBpLvExpInfo()
    local lvY = (G_SH - 250) - (G_getPy(banner) - G_getH(banner))
    local lvBg = G_addSp(banner, ccp(10,lvY), "acFlzb_lbBkg.png", {anchorCcp=ccp(0,1), childNum=100})
    self.zlLvLb = G_addLb(lvBg, ccp(G_getW(lvBg)*0.5, 55), tostring(bpInfo.level or 0), 30, {anchorCcp=ccp(0.5,0.5), childNum=2, fColor=ccc3(255,254,203)})
    G_addSp(lvBg, ccp(G_getW(lvBg)*0.5,25), "acFlzb_djcd.png", {anchorCcp=ccp(0.5,0.5)})
    G_addWrapLb(lvBg, ccp(G_getW(lvBg)*0.5, 25), "LV", G_getLS(22,18), G_getW(lvBg)-10, {anchorCcp=ccp(0.5,0.5), lbType="center", fColor=ccc3(255,255,255)})

    local drawProp = acCcmzVoApi:getAcCfg("drawProp")
    local drawPropData = FormatItem(drawProp, nil, true) or {}
    self.drawPropItem = drawPropData[1]
    if self.drawPropItem then
        G_addItem(banner, self.layerNum+1, ccp(100,80), 50, self.drawPropItem, {anchorCcp=ccp(0,0.5), touchNum=13, isHideInfoPanelNum=true, isNoBg=true})
    else
        G_addSp(banner, ccp(100,80), "ac_ccmz_zl_icon2.png", {anchorCcp=ccp(0,0.5), scale=0.55})
    end
    local drawNum = self.drawPropItem and acCcmzVoApi:getProNum(self.drawPropItem.key) or acCcmzVoApi:getProNum("p1")
    self.zlPropNumLb = G_addLb(banner, ccp(150,80), "X"..drawNum, G_getLS(20,20), {anchorCcp=ccp(0,0.5),fColor=ccc3(255,255,255)})

    local showMaxExp = tonumber(bpInfo.maxExp or 0) or 0
    local safeMaxExp = math.max(showMaxExp, 1)
    local showCurExp = tonumber(bpInfo.curExp or 0) or 0
    local proStr = showCurExp .. " / " .. showMaxExp
    self.zlProBkg, self.zlProSp, self.zlProLb = G_addPro(banner, ccp(100,50), "acFlzb_pro.png", "acFlzb_proBkg.png", showCurExp, safeMaxExp, {anchorCcp=ccp(0,0.5), childNum=2, proStr=proStr})
    if self.zlProLb then
        self.zlProLb:setColor(ccc3(115,97,76))
        self.zlProLb:setFontSize(G_getLS(20,16))
        self.zlProLb:setVisible(bpInfo.isMax ~= true)
    end
    local taskExpTips = getlocal("ac_flzb_lb4")
    G_addWrapLb(banner, ccp(100,25), taskExpTips, G_getLS(20,16), 360, {lbType="left", anchorCcp=ccp(0,0.5), fColor=G_ColorBlue})

    local function unlockFun()
        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local btnState = self.unlockBtnState or 1
        if btnState == 1 then
            acCcmzVoApi:showGiftSD(self.layerNum, self, function()
                self:refresh()
            end)
        elseif btnState == 2 then
            acCcmzVoApi:claimSupplyReward(function()
                self:refresh()
            end)
        end
    end
    local unlockStr = getlocal("activity_fbReward_unlock")
    local temp
    self.unlockBtn, temp, self.unlockBtnLb = G_addBtn(banner, self.layerNum, ccp(G_getW(banner)-114, 41), unlockStr, "newUI_btn4.png", "newUI_btn4.png", unlockFun, {anchorCcp=ccp(0.5,0.5), touchNum=13})
    self:updateUnlockBtnState()

    self.rewardHeaderTb = {}
    local tabArr = {
        {sp = "ac_ccmz_zl_tab0.png", str = getlocal("RankScene_star"), pos = ccp(0,-68), color = ccc3(183,247,255)},
        {sp = "ac_ccmz_zl_tab1.png", str = getlocal("ac_yfqh_lb2_v2"), pos = ccp(95,-78), color = ccc3(255,255,255)},
        {sp = "ac_ccmz_zl_tab2.png", str = getlocal("ac_jdgf_zl_tab2"), pos = ccp(363,-78), color = ccc3(254,235,166)},
    }
    for k,v in pairs(tabArr) do
        local tabSp = G_addSp(banner, v.pos, v.sp, {anchorCcp=ccp(0,1),scale=1})
        table.insert(self.rewardHeaderTb, tabSp)
        G_addLb(tabSp, ccp(G_getW(tabSp)/2,G_getH(tabSp)/2 + 6), v.str, G_getLS(20,18), {anchorCcp=ccp(0.5,0.5),fColor = v.color})
    end

    self.tvData = acCcmzVoApi:getAcCfg("bpList") or {}
    self.tvLen = SizeOfTable(self.tvData)
    self.cellH = 108
    self.showReward = 5
    self.fenLanIndex = self.showReward - 1

    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tvPosY = 117
    local tvHeight = G_SH - 465 - 117
    if tvHeight < 1 then
        tvHeight = 1
    end
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW,tvHeight),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(0,self.tvPosY))
    self.bgLayer:addChild(self.tv)

    self:initLvRewardMaskTouch()

    self:initBottomView()

    self:initInnerTabs()
    self:scrollToCurrentLevel()
end

function acCcmzTab2:initLvRewardMaskTouch()
    local touchNum = 3
    local touchPriority = -(self.layerNum - 1) * 20 - touchNum

    local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    topForbidSp:setContentSize(CCSizeMake(G_SW, G_SH))
    topForbidSp:setTouchPriority(touchPriority)
    topForbidSp:setAnchorPoint(ccp(0, 0))
    topForbidSp:setPosition(ccp(0, 768))
    topForbidSp:setVisible(false)
    self.bgLayer:addChild(topForbidSp)
    self.lvMaskTopSp = topForbidSp

    local bottomForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    bottomForbidSp:setContentSize(CCSizeMake(G_SW, G_SH))
    bottomForbidSp:setTouchPriority(touchPriority)
    bottomForbidSp:setAnchorPoint(ccp(0, 1))
    bottomForbidSp:setPosition(ccp(0, self.tvPosY or 117))
    bottomForbidSp:setVisible(false)
    self.bgLayer:addChild(bottomForbidSp)
    self.lvMaskBottomSp = bottomForbidSp
end

function acCcmzTab2:setLvRewardMaskTouchEnabled(isEnabled)
    if self.lvMaskTopSp == nil or tolua.isnull(self.lvMaskTopSp) == true or self.lvMaskBottomSp == nil or tolua.isnull(self.lvMaskBottomSp) == true then
        self:initLvRewardMaskTouch()
    end
    if isEnabled == true then
        self.lvMaskTopSp:setPosition(ccp(0, 768))
        self.lvMaskBottomSp:setPosition(ccp(0, self.tvPosY or 117))
    else
        -- 挪到屏幕外，避免拦截任务页触摸；不做节点销毁，降低切页开销
        local sh = G_SH or 1136
        self.lvMaskTopSp:setPosition(ccp(0, sh * 2))
        self.lvMaskBottomSp:setPosition(ccp(0, -sh))
    end
end

function acCcmzTab2:initInnerTabs()
    local lvRewardTabName = getlocal("acFsjnl_taskLvRwd")
    self.innerTabTb = {lvRewardTabName, getlocal("dailyTaskPage")}
    self.innerTabs = {}

    local tabMenu = CCMenu:create()
    tabMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    tabMenu:setPosition(0,0)
    self.banner:addChild(tabMenu,10)
    self.innerTabMenu = tabMenu

    for idx, tabStr in ipairs(self.innerTabTb) do
        local picName,picNameDown = self:getTabBtnPic(2, idx)
        local tabBtnItem = CCMenuItemImage:create(picName, picNameDown, picNameDown)
        tabBtnItem:setAnchorPoint(ccp(0.5,0.5))

        local function tabClick()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            self:onInnerTabClick(idx)
        end
        tabBtnItem:registerScriptTapHandler(tabClick)

        local lb = GetTTFLabelWrap(tabStr, G_getLS(self.titleSize or 26, 18), CCSizeMake((self.bgLayer:getContentSize().width-60)/2, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
        lb:setPosition(ccp(tabBtnItem:getContentSize().width/2,tabBtnItem:getContentSize().height/2))
        lb:setTag(31)
        tabBtnItem:addChild(lb,1)

        tabMenu:addChild(tabBtnItem)
        table.insert(self.innerTabs, tabBtnItem)
        if idx == 2 then
            self.taskTabRedPoint = G_addRedPointSp(tabBtnItem, ccp(tabBtnItem:getContentSize().width - 10, tabBtnItem:getContentSize().height - 8), 0.8)
            if self.taskTabRedPoint then
                self.taskTabRedPoint:setVisible(false)
            end
        end
    end

    self.selectedInnerTabIndex = 1
    self:resetInnerTabs()
    self:switchInnerTab(1)
    self:refreshTaskRedPoint()
end

function acCcmzTab2:resetInnerTabs()
    if self.innerTabs == nil then
        return
    end
    local tabTopGap = 3
    local bannerLeftX = G_getPx(self.banner) - G_getW(self.banner)/2
    for idx, tabBtnItem in ipairs(self.innerTabs) do
        local tabPosY = -tabTopGap - tabBtnItem:getContentSize().height/2
        local globalX
        if idx == 1 then
            globalX = tabBtnItem:getContentSize().width/2 + 20
        else
            globalX = tabBtnItem:getContentSize().width/2 + 24 + tabBtnItem:getContentSize().width
        end
        tabBtnItem:setPosition(globalX - bannerLeftX, tabPosY)

        local isSelected = (idx == self.selectedInnerTabIndex)
        tabBtnItem:setEnabled(not isSelected)
        local tabBtnLabel = tolua.cast(tabBtnItem:getChildByTag(31),"CCLabelTTF")
        if tabBtnLabel then
            tabBtnLabel:setColor(self:getTabLbColor(isSelected and 2 or 1))
        end
    end
end

function acCcmzTab2:onInnerTabClick(idx)
    if self.selectedInnerTabIndex == idx then
        return
    end
    self.selectedInnerTabIndex = idx
    self:resetInnerTabs()
    self:switchInnerTab(idx)
end

function acCcmzTab2:setRewardHeaderVisible(isVisible)
    if self.rewardHeaderTb then
        for _, tabSp in ipairs(self.rewardHeaderTb) do
            tabSp:setVisible(isVisible)
        end
    end
end

function acCcmzTab2:initTaskLayer()
    if self.taskLayer then
        return
    end
    self.taskLayer = CCLayer:create()
    self.taskLayer:setContentSize(CCSizeMake(G_SW, G_SH))
    self.taskLayer:setAnchorPoint(ccp(0,0))
    self.taskLayer:setPosition(ccp(999333,0))
    self.taskLayer:setVisible(false)
    self.bgLayer:addChild(self.taskLayer,2)

    self:initTaskTabContent()
end

function acCcmzTab2:initBottomView()
    if self.bottomViewBg then
        return
    end
    self.bottomViewBg = G_addSp(self.bgLayer, ccp(G_SW/2,0), "ac_ccmz_zl_bottom.png", {anchorCcp=ccp(0.5,0), childNum=8})
    self.bottomViewContent = CCLayer:create()
    self.bottomViewContent:setAnchorPoint(ccp(0,0))
    self.bottomViewContent:setContentSize(CCSizeMake(G_SW,100))
    self.bottomViewContent:setPosition(ccp(0,7))
    self.bottomViewBg:addChild(self.bottomViewContent)
    self:updateFenLan()
end

function acCcmzTab2:getBottomViewIndexByScroll()
    if self.tvLen <= 0 then
        return 0
    end
    if self.tv == nil then
        return math.max(0, self.tvLen - 1)
    end
    local showReward = self.showReward or 5
    local recordPoint = self.tv:getRecordPoint() or ccp(0,0)
    local maxIndex = math.floor(self.tvLen / showReward)
    local curIndex = math.ceil((-recordPoint.y - self.cellH)/(self.cellH * showReward))
    local newIndex = math.min(maxIndex, (maxIndex - curIndex + 1)) * showReward - 1
    if newIndex < 0 then
        newIndex = 0
    elseif newIndex > self.tvLen - 1 then
        newIndex = self.tvLen - 1
    end
    return newIndex
end

function acCcmzTab2:getRewardIconPosX(itemIdx, itemCount)
    if tonumber(itemCount or 0) <= 1 then
        return 101
    end
    if tonumber(itemCount or 0) == 2 then
        return itemIdx == 1 and 61 or 141
    end
    return 61 + (itemIdx - 1) * 80
end

function acCcmzTab2:renderBottomViewByIndex(index)
    if self.bottomViewContent == nil then
        return
    end
    self.bottomViewContent:removeAllChildrenWithCleanup(true)
    local data = self.tvData and self.tvData[index]
    if data == nil then
        return
    end

    local zlState = acCcmzVoApi:getZlState(index)
    local isZgUnlocked = acCcmzVoApi:getRechargeState()
    local cellH = 108
    local midY = cellH/2 + 8

    local gk = G_addSp(self.bottomViewContent, ccp(36,midY), "ac_ccmz_zl_icon1.png", {anchorCcp=ccp(0.5,0.5)})
    G_addLb(gk, ccp(G_getW(gk)/2,G_getH(gk)/2), index, G_getLS(20,20), {anchorCcp=ccp(0.5,0.5),fColor=ccc3(255,255,255)})

    local rbg_1 = zlState.basic == 1 and "ac_ccmz_zl_cbg1_2.png" or "ac_ccmz_zl_cbg1_1.png"
    local rbg_2 = zlState.advanced == 1 and "ac_ccmz_zl_cbg2_2.png" or "ac_ccmz_zl_cbg2_1.png"

    local rbg1 = G_addSp(self.bottomViewContent, ccp(95,cellH), rbg_1, {anchorCcp=ccp(0,1)})
    local rbg2 = G_addSp(self.bottomViewContent, ccp(364,cellH), rbg_2, {anchorCcp=ccp(0,1)})

    local rd1 = FormatItem(data.r, true, true) or {}
    for k,v in ipairs(rd1) do
        local x = self:getRewardIconPosX(k, #rd1)
        local icon = G_addItem(rbg1, self.layerNum, ccp(x,50), 65, v, {isShowNum=true, touchNum=2, anchorCcp=ccp(0,0.5)})
        if zlState.basic == 2 then
            G_addScale9Sp(icon, getCenterPoint(icon), "BlackBg.png", CCRect(4, 4, 2, 2), CCSizeMake(icon:getContentSize().width, icon:getContentSize().height), {anchorCcp=ccp(0.5,0.5), childNum=1, opacity=180})
            G_addSp(icon, getCenterPoint(icon), "ac_ccmz_zl_get.png", {scale=2, anchorCcp=ccp(0.5,0.5)})
        end
    end

    local rd2 = FormatItem(data.r1, true, true) or {}
    for k,v in ipairs(rd2) do
        local x = self:getRewardIconPosX(k, #rd2)
        local icon = G_addItem(rbg2, self.layerNum, ccp(x,50), 65, v, {isShowNum=true, touchNum=2, anchorCcp=ccp(0,0.5)})
        if zlState.advanced == 2 then
            G_addScale9Sp(icon, getCenterPoint(icon), "BlackBg.png", CCRect(4, 4, 2, 2), CCSizeMake(icon:getContentSize().width, icon:getContentSize().height), {anchorCcp=ccp(0.5,0.5), childNum=1, opacity=180})
            G_addSp(icon, getCenterPoint(icon), "ac_ccmz_zl_get.png", {scale=2, anchorCcp=ccp(0.5,0.5)})
        elseif isZgUnlocked ~= true then
            G_addSp(icon, ccp(G_getW(icon),G_getH(icon)), "ac_ccmz_zl_lock.png", {scale=2, anchorCcp=ccp(1,1)})
        elseif zlState.advanced == 0 then
            icon:setColor(ccc3(150,150,150))
        end
    end
end

function acCcmzTab2:updateFenLan()
    if self.bottomViewBg == nil then
        return
    end
    self:renderBottomViewByIndex((self.fenLanIndex or 0) + 1)
end

function acCcmzTab2:updateBottomView(force)
    if self.selectedInnerTabIndex ~= 1 or self.bottomViewBg == nil then
        return
    end
    local newIndex = self:getBottomViewIndexByScroll()
    if force ~= true and newIndex == self.fenLanIndex then
        return
    end
    self.fenLanIndex = newIndex
    self:updateFenLan()
end

function acCcmzTab2:initTaskTabContent()
    if self.taskLayer == nil or self.taskTv then
        return
    end

    self.taskTvY = 0
    self.taskTvH = G_SH - 463
    if self.taskTvH < 1 then
        self.taskTvH = 1
    end
    self.taskCellH = 135
    self.taskData = acCcmzVoApi:getAcTaskInfo() or {}

    local function callFun(cell, idx, cellH)
        self:taskTvHandler(cell, idx, cellH)
    end
    local function callFun2(isMoved)
        self.isTaskMoved = isMoved
    end
    self.taskTv = G_addTv2(self.taskLayer, ccp(0, self.taskTvY), self.layerNum, CCSizeMake(G_SW, self.taskTvH), callFun, callFun2, self.taskCellH, #self.taskData, {childNum = 3})

    local leftTime = G_getWeeTs(base.serverTime + 86400) - base.serverTime
    if leftTime < 0 then
        leftTime = 0
    end
    self.taskTimeLb = G_addWrapLb(self.taskLayer, ccp(G_SW / 2, self.taskTvY + self.taskTvH + 20), getlocal("ac_sjbjc_lb12", {GetTimeStrForFleetSlot(leftTime)}), G_getLS(20,18), G_SW - 20, {fColor11 = G_ColorYellowPro, anchorCcp = ccp(0.5,0.5), childNum = 3, lbType = "center", lbTypeV = "center"})
end

function acCcmzTab2:taskTvHandler(cell, idx, cellH)
    local allInfo = self.taskData and self.taskData[idx + 1]
    if allInfo == nil then
        return
    end
    local cfg = allInfo.tCfg or {}
    local taskSchedule = allInfo.finishNum or 0
    local maxNum = cfg.v or 0
    local curNum = math.min(maxNum, taskSchedule)

    local backSprite = G_addScale9Sp(cell, ccp(G_SW / 2, 135), "ac_bzld_task_bg.png", CCRect(285, 100, 10, 5), CCSizeMake(G_SW - 20, 130), {anchorCcp = ccp(0.5, 1), childNum = 1, touchNum = 1, layerNum = self.layerNum})
    local bkgH = G_getH(backSprite)

    local taskTitleBkg = G_addSp(backSprite, ccp(2, bkgH - 3), "ac_bzld_task_title_bg.png", {anchorCcp = ccp(0, 1), childNum = 2})
    local taskName = G_getTaskName(cfg.k, {curNum, maxNum})
    local taskNameLb = GetTTFLabelWrap(taskName, G_getLS(20,18), CCSizeMake(600, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
    taskNameLb:setPosition(15, G_getH(taskTitleBkg) / 2)
    taskNameLb:setAnchorPoint(ccp(0, 0.5))
    taskTitleBkg:addChild(taskNameLb)

    local award = FormatItem(cfg.r, nil, true) or {}
    for j = 1, #award do
        local icon, iconScale = G_getItemIcon(award[j], 70, true, self.layerNum)
        icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
        icon:setAnchorPoint(ccp(0, 0.5))
        icon:setPosition(ccp(25 + (j - 1) * 80, 45))
        backSprite:addChild(icon)
        if award[j].k == "p" then
            G_showPropDetail2(award[j].key, icon, nil, nil, self.layerNum, nil, -326, nil, -(self.layerNum - 1) * 20 - 3)
        end

        local rewardNum = award[j].num
        -- if showDouble then
        --     rewardNum = rewardNum * 2
        -- end
        local numLabel = GetTTFLabel("x" .. FormatNumber(rewardNum), 20 / iconScale)
        numLabel:setAnchorPoint(ccp(1, 0))
        numLabel:setPosition(icon:getContentSize().width - 10, 5)
        icon:addChild(numLabel, 1)
    end

    local taskStatus = allInfo.tStatus -- 0 可领奖 1 未完成 2 已领取
    local isContinue = allInfo.isContinue or false
    local needRecharge = allInfo.needRecharge or false
    local btnStr = getlocal("activity_heartOfIron_goto")
    if taskStatus == 0 then
        if isContinue then
            btnStr = getlocal("continue_to_receive")
        else
            btnStr = getlocal("daily_scene_get")
        end
    elseif taskStatus == 2 then
        btnStr = getlocal("activity_hadReward")
    end

    local function listBtnCallback()
        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if taskStatus == 1 then
            if cfg.k == "dl2" then
                G_showTipsDialog(getlocal("activity_hadReward"))
            elseif cfg.k == "gb" then
                vipVoApi:showRechargeDialog(self.layerNum + 1)
            elseif cfg.k == "fa" or cfg.k == "bb" or cfg.k == "km" or cfg.k == "ld" then
                G_goToDialog(cfg.k, self.layerNum + 1, true)
            else
                G_goToDialog2(cfg.k, self.layerNum + 1, true)
            end
        elseif taskStatus == 0 then
            if needRecharge then
                if acCcmzVoApi.showGiftSD then
                    acCcmzVoApi:showGiftSD(self.layerNum, self, function()
                        self:refresh()
                    end)
                else
                    G_showTipsDialog(getlocal("activity_fbReward_unlock"))
                end
            else
                acCcmzVoApi:getTaskReward(allInfo.tIndex, function()
                    self:refresh()
                end)
            end
        end
    end

    local btnPosX, btnPosY = 530, 55
    local btnItem
    local btnPic1, btnDownPic1 = "newUI_btn4.png", "newUI_btn4.png"
    local btnPic2, btnDownPic2 = "newUI_btn6.png", "newUI_btn6.png"
    if taskStatus == 1 then
        btnItem = GetButtonItem(btnPic1, btnDownPic1, btnDownPic1, listBtnCallback, nil, " ", G_getLS(22,18))
    else
        btnItem = GetButtonItem(btnPic2, btnDownPic2, btnDownPic2, listBtnCallback, nil, " ", G_getLS(22,18))
    end
    local btnMenu = CCMenu:createWithItem(btnItem)
    btnMenu:setPosition(ccp(btnPosX, btnPosY))
    btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    backSprite:addChild(btnMenu, 2)

    local btnLabel = GetTTFLabel(btnStr, G_getLS(20,16))
    btnLabel:setAnchorPoint(ccp(0.5, 0.5))
    btnLabel:setPosition(btnPosX, btnPosY)
    backSprite:addChild(btnLabel, 3)

    if taskStatus == 2 then
        btnItem:setEnabled(false)
    else
        btnItem:setEnabled(true)
    end
end

function acCcmzTab2:refreshTaskTabContent()
    local acVo = acCcmzVoApi:getAcVo()
    if acVo ~= nil and activityVoApi:isStart(acVo) == true then
        self.taskData = acCcmzVoApi:getAcTaskInfo() or {}
        if self.taskTv ~= nil then
            local recordPoint = self.taskTv:getRecordPoint()
            self.taskTv:reloadData()
            self.taskTv:recoverToRecordPoint(recordPoint)
        end
        if G_isNull(self.taskTimeLb) == false then
            local leftTime = G_getWeeTs(base.serverTime + 86400) - base.serverTime
            if leftTime < 0 then
                leftTime = 0
            end
            self.taskTimeLb:setString(getlocal("ac_sjbjc_lb12", {GetTimeStrForFleetSlot(leftTime)}))
        end
    end
    self:refreshTaskRedPoint()
end

function acCcmzTab2:refreshTaskRedPoint()
    local hasTaskReward = acCcmzVoApi:checkTaskReward()
    if self.taskTabRedPoint and G_isNull(self.taskTabRedPoint) == false then
        self.taskTabRedPoint:setVisible(hasTaskReward)
    end
    if self.parent and self.parent.refreshRedPoint then
        self.parent:refreshRedPoint()
    end
end

function acCcmzTab2:updateTopBpInfo()
    local bpInfo = acCcmzVoApi:getBpLvExpInfo()
    if self.zlLvLb then
        self.zlLvLb:setString(tostring(bpInfo.level or 0))
    end
    if self.zlPropNumLb then
        local key = self.drawPropItem and self.drawPropItem.key or "p1"
        self.zlPropNumLb:setString("X"..acCcmzVoApi:getProNum(key))
    end
    local showMaxExp = tonumber(bpInfo.maxExp or 0) or 0
    local safeMaxExp = math.max(showMaxExp, 1)
    local showCurExp = tonumber(bpInfo.curExp or 0) or 0
    if showCurExp < 0 then
        showCurExp = 0
    elseif showCurExp > safeMaxExp then
        showCurExp = safeMaxExp
    end
    if self.zlProSp then
        self.zlProSp:setScaleX(showCurExp/safeMaxExp)
    end
    if self.zlProLb then
        self.zlProLb:setString(showCurExp .. " / " .. showMaxExp)
        self.zlProLb:setVisible(bpInfo.isMax ~= true)
    end
end

function acCcmzTab2:updateUnlockBtnState()
    if self.unlockBtn == nil then
        return
    end
    local btnState = 1
    if acCcmzVoApi:getRechargeState() then
        if acCcmzVoApi:hasSupplyReward() then
            btnState = 2
        else
            btnState = 3
        end
    end
    self.unlockBtnState = btnState

    local unlockStr = getlocal("activity_fbReward_unlock")
    local unlockedStr = getlocal("backstage30650")
    if unlockedStr == "backstage30650" or unlockedStr == "" then
        unlockedStr = getlocal("hasBuy")
    end
    local claimStr = getlocal("daily_scene_get")

    local showStr = unlockStr
    local enableBtn = true
    if btnState == 2 then
        showStr = claimStr
        enableBtn = true
    elseif btnState == 3 then
        showStr = unlockedStr
        enableBtn = false
    end
    if self.unlockBtnLb then
        self.unlockBtnLb:setString(showStr)
    else
        local lb = tolua.cast(self.unlockBtn:getChildByTag(101), "CCLabelTTF")
        if lb then
            self.unlockBtnLb = lb
            self.unlockBtnLb:setString(showStr)
        end
    end
    self.unlockBtn:setEnabled(enableBtn)
end

function acCcmzTab2:switchInnerTab(idx)
    if idx == 1 then
        self:setLvRewardMaskTouchEnabled(true)
        self:setRewardHeaderVisible(true)
        if self.bottomViewBg then
            self.bottomViewBg:setVisible(true)
        end
        if self.taskLayer then
            self.taskLayer:setPosition(ccp(999333,0))
            self.taskLayer:setVisible(false)
        end
        if self.tv then
            self.tv:setPosition(ccp(0,self.tvPosY or 117))
            self.tv:setVisible(true)
            local recordPoint = self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end
        self:updateTopBpInfo()
        self:updateUnlockBtnState()
        self:updateBottomView(true)
    else
        self:setLvRewardMaskTouchEnabled(false)
        self:setRewardHeaderVisible(false)
        if self.bottomViewBg then
            self.bottomViewBg:setVisible(false)
        end
        self:initTaskLayer()
        if self.tv then
            self.tv:setPosition(ccp(999333,0))
            self.tv:setVisible(false)
        end
        if self.taskLayer then
            self.taskLayer:setPosition(ccp(0,0))
            self.taskLayer:setVisible(true)
        end
        self:refreshTaskTabContent()
    end
end

function acCcmzTab2:scrollToCurrentLevel()
    G_DelayTime(self.bgLayer, function()
        if self.tv and self.tvData and self.selectedInnerTabIndex == 1 then
            local cellHeight = 108
            local viewHeight = self.tv:getViewSize().height
            local totalCells = SizeOfTable(self.tvData)
            local totalContentHeight = totalCells * cellHeight
            if totalContentHeight <= viewHeight then
                return
            end

            local targetIndex
            for i = 1, totalCells do
                local zlState = acCcmzVoApi:getZlState(i)
                if zlState.basic == 1 or zlState.advanced == 1 then
                    targetIndex = i
                    break
                end
            end

            if not targetIndex then
                local bpInfo = acCcmzVoApi:getBpLvExpInfo()
                local currentLevel = tonumber(bpInfo.level or 0) or 0
                if currentLevel <= 0 then
                    return
                end
                targetIndex = math.min(currentLevel, totalCells)
            end

            local cellIndex = targetIndex - 1
            local tvPosY = math.min(viewHeight - totalContentHeight + cellHeight * cellIndex, 0)
            self.tv:recoverToRecordPoint(ccp(0, tvPosY))
        end
    end, 0.1)
end

-- 这里是tableView的详细逻辑 handler:方法索引 fn:方法名 idx:cell索引 cel:cell
function acCcmzTab2:eventHandler(handler,fn,idx,cel)
    local cellH = 108
    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(self.tvData)
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(G_SW,cellH)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local index = idx + 1

        local function checkTvScroll()
            if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                local zlState = acCcmzVoApi:getZlState(index)
                if zlState.basic == 1 or zlState.advanced == 1 then
                    acCcmzVoApi:requestBpReward(function()
                        self:refresh()
                    end)
                    return false
                end
                return true
            else
                return false
            end
        end

        local data = self.tvData[index]
        local midY = cellH / 2 + 8
        if data then
            self.vo = acCcmzVoApi:getAcVo()
            local zlState = acCcmzVoApi:getZlState(index)
            local isZgUnlocked = acCcmzVoApi:getRechargeState()
            local bpInfo = acCcmzVoApi:getBpLvExpInfo()
            local level = tonumber(bpInfo.level or 0) or 0

            local linePic = (level >= index) and "ac_ccmz_zl_line2.png" or "ac_ccmz_zl_line1.png"
            local line = G_addSp(cell, ccp(36,midY), linePic, {anchorCcp=ccp(0.5,1)})
            local gk = G_addSp(cell, ccp(36,midY), "ac_ccmz_zl_icon1.png", {anchorCcp=ccp(0.5,0.5)})
            G_addLb(gk, ccp(G_getW(gk)/2,G_getH(gk)/2), index, G_getLS(20,20), {anchorCcp=ccp(0.5,0.5),fColor = ccc3(255,255,255)})

            local rbg_1 = zlState.basic == 1 and "ac_ccmz_zl_cbg1_2.png" or "ac_ccmz_zl_cbg1_1.png"
            local rbg_2 = zlState.advanced == 1 and "ac_ccmz_zl_cbg2_2.png" or "ac_ccmz_zl_cbg2_1.png"

            local rbg1 = G_addSp(cell, ccp(95,cellH), rbg_1, {anchorCcp=ccp(0,1)})
            local rbg2 = G_addSp(cell, ccp(364,cellH), rbg_2, {anchorCcp=ccp(0,1)})

            local rmask1 = G_addSp(rbg1, ccp(0,0), "ac_ccmz_zl_cbg_mask.png", {childNum = 5 ,NoTouch=true,anchorCcp=ccp(0,0)})
            local rmask2 = G_addSp(rbg2, ccp(0,0), "ac_ccmz_zl_cbg_mask.png", {childNum = 5 ,NoTouch=true,anchorCcp=ccp(0,0)})
            rmask1:setVisible(zlState.basic == 0)
            rmask2:setVisible(zlState.advanced == 0)

            local rd1 = FormatItem(data.r,true,true) or {}
            for k,v in ipairs(rd1) do
                local x = self:getRewardIconPosX(k, #rd1)
                local icon = G_addItem(rbg1,self.layerNum,ccp(x,50),65,v,{callFun = checkTvScroll,isShowNum = true,touchNum = 2,anchorCcp = ccp(0,0.5)})
                if zlState.basic == 2 then
                    G_addScale9Sp(icon, getCenterPoint(icon), "BlackBg.png", CCRect(4, 4, 2, 2), CCSizeMake(icon:getContentSize().width, icon:getContentSize().height), {anchorCcp=ccp(0.5,0.5), childNum=1, opacity=180})
                    G_addSp(icon, getCenterPoint(icon), "ac_ccmz_zl_get.png", {scale = 2,anchorCcp=ccp(0.5,0.5)})
                end
            end

            local rd2 = FormatItem(data.r1,true,true) or {}
            for k,v in ipairs(rd2) do
                local x = self:getRewardIconPosX(k, #rd2)
                local icon = G_addItem(rbg2,self.layerNum,ccp(x,50),65,v,{callFun = checkTvScroll,isShowNum = true,touchNum = 2,anchorCcp = ccp(0,0.5)})
                if zlState.advanced == 2 then
                    G_addScale9Sp(icon, getCenterPoint(icon), "BlackBg.png", CCRect(4, 4, 2, 2), CCSizeMake(icon:getContentSize().width, icon:getContentSize().height), {anchorCcp=ccp(0.5,0.5), childNum=1, opacity=180})
                    G_addSp(icon, getCenterPoint(icon), "ac_ccmz_zl_get.png", {scale = 2,anchorCcp=ccp(0.5,0.5)})
                elseif isZgUnlocked ~= true then
                    G_addSp(icon,ccp(G_getW(icon),G_getH(icon)), "ac_ccmz_zl_lock.png", {scale = 2,anchorCcp=ccp(1,1)})
                elseif zlState.advanced == 0 then
                    icon:setColor(ccc3(150, 150, 150))
                end
            end

            if index == SizeOfTable(self.tvData) then
                line:setVisible(false)
            end
        end

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded" then

    end
end

function acCcmzTab2:refresh()
    self.vo = acCcmzVoApi:getAcVo()
    self:updateTopBpInfo()
    self:updateUnlockBtnState()
    if self.selectedInnerTabIndex == 1 and self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
        self:updateBottomView(true)
    elseif self.selectedInnerTabIndex == 2 then
        self:refreshTaskTabContent()
    end
    self:refreshTaskRedPoint()
end

function acCcmzTab2:tick()
    self:updateBottomView()
    if self.selectedInnerTabIndex == 2 and G_isNull(self.taskTimeLb) == false then
        local leftTime = G_getWeeTs(base.serverTime + 86400) - base.serverTime
        if leftTime < 0 then
            self:refreshTaskTabContent()
        else
            self.taskTimeLb:setString(getlocal("ac_sjbjc_lb12", {GetTimeStrForFleetSlot(leftTime)}))
        end
    end
end

function acCcmzTab2:dispose()
    self.innerTabs = nil
    self.innerTabMenu = nil
    self.rewardHeaderTb = nil
    self.taskLayer = nil
    self.drawPropItem = nil
    self.unlockBtn = nil
    self.unlockBtnLb = nil
    self.bottomViewBg = nil
    self.bottomViewContent = nil
    self.fenLanIndex = nil
    self.tvLen = nil
    self.cellH = nil
    self.showReward = nil
    self.taskTv = nil
    self.taskData = nil
    self.taskTimeLb = nil
    self.taskTabRedPoint = nil
    self.taskTvY = nil
    self.taskTvH = nil
    self.taskCellH = nil
    self.lvMaskTopSp = nil
    self.lvMaskBottomSp = nil

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self=nil
end
