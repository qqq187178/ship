-- 军团宴会 宴会开启界面 tab3
acAllianceDinnerTab3=commonDialog:new()

function acAllianceDinnerTab3:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self
    nc.enterFlag = false
    nc.showPrepareFlag = false

    return nc
end

function acAllianceDinnerTab3:dispose()
    self.enterFlag = false
    eventDispatcher:removeEventListener("allianceDinner.receiveCheerReq", self.refreshCheerReq)
    self.refreshCheerReq = nil

    eventDispatcher:removeEventListener("allianceDinner.cheerSuccess", self.cheerSuccessFunc)
    self.cheerSuccessFunc = nil

    eventDispatcher:removeEventListener("allianceDinner.receiveBroadcast", self.broadcastFunc)
    self.broadcastFunc = nil

    eventDispatcher:removeEventListener("allianceDinner.otherCheerSuccess", self.otherCheerSuccessFunc)
    self.otherCheerSuccessFunc = nil

    G_rj("public/acAllianceDinner/ac_ADinner_banner.jpg")
    G_rj("public/acAllianceDinner/ac_ADinner_bkg_lv1.jpg")
    G_rj("public/acAllianceDinner/ac_ADinner_bkg_lv2.jpg")
    G_rj("public/acAllianceDinner/ac_ADinner_bkg_lv3.jpg")
    G_rj("public/acAllianceDinner/ac_ADinner_bkg2.jpg")
    self.layerNum = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end

function acAllianceDinnerTab3:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    local vo = acAllianceDinnerVoApi:getAcVo()
    local selfDonateSchedule = acAllianceDinnerVoApi:getSelfDonateSchedule()
    local needSchedule = acAllianceDinnerVoApi:getAcCfg("donateNums")
    self.lastEatTime = 0
    if acAllianceDinnerVoApi:checkDinnerOpen() == true and selfDonateSchedule >= needSchedule then -- 宴会已经开了并且自己的捐献进度足够
        self.lastEatTime = vo.lastEatTime == 0 and base.serverTime or vo.lastEatTime
    end

    self:initTableView()

    -- 准备开启的状态
    self:refreshPrepareOpenContent()

    -- 碰杯提示部分
    local cheerInfoBg = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, G_SH - G_is5x(510, 470)), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, 300), {anchorCcp=ccp(0.5, 1), childNum=4, opacity=0})
    self.cheerInfoBg = cheerInfoBg

    -- 已开启的状态
    self:refreshOpenContent()

    -- 料理当前的状态（正在配餐中、可以食用、使用次数达到上限）
    self:refreshDinnerContent()

    -- 料理图标
    self:addDishPic()

    -- 初始状态
    self:hideEnter()
    self:hideDinnerStatus()
    self:hideFoodSp()
    self:hideCheerInfo()
    self:showPrepare()

    -- 碰杯申请的监听
    local function refreshCheerReq(event, data)
        self:refreshReqTips()
    end
    self.refreshCheerReq = refreshCheerReq
    eventDispatcher:addEventListener("allianceDinner.receiveCheerReq", refreshCheerReq)

    -- 碰杯成功的监听
    local function cheerSuccessFunc(event, data)
        self:addCheerEff()
        self:refreshReqTips()
    end
    self.cheerSuccessFunc = cheerSuccessFunc
    eventDispatcher:addEventListener("allianceDinner.cheerSuccess", cheerSuccessFunc)

    -- 广播消息的推送
    local function broadcastFunc(event, data)
        self:reloadNoticeData()
    end
    self.broadcastFunc = broadcastFunc
    eventDispatcher:addEventListener("allianceDinner.receiveBroadcast", broadcastFunc)

    -- 别人碰杯成功
    local function otherCheerSuccessFunc(event, data)
        local selfUid = playerVoApi:getUid()
        if selfUid == data.agreeUid or selfUid == data.fromUid then
		else
            self:addCheerEff()
		end
        self:reloadNoticeData()
    end
    self.otherCheerSuccessFunc = otherCheerSuccessFunc
    eventDispatcher:addEventListener("allianceDinner.otherCheerSuccess", otherCheerSuccessFunc)

    return self.bgLayer
end

function acAllianceDinnerTab3:initTableView()
end

----------------------------------------------------------------
function acAllianceDinnerTab3:refreshPrepareOpenContent()
    if self.prepareBg and tolua.cast(self.prepareBg, "LuaCCScale9Sprite") then
        self.prepareBg:removeFromParentAndCleanup(true)
        self.prepareBg = nil
    end
    local prepareBg = G_addScale9Sp(self.bgLayer, ccp(99999, 0), "BlackAlphaBg.png", CCRect(10,10,1,1), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0, 0), childNum=3, opacity=0})
    self.prepareBg = prepareBg

    if acAllianceDinnerVoApi:checkDinnerOpen() == false or self.enterFlag == false then
        prepareBg:setPositionX(0)
    end

    local selfAlliance=allianceVoApi:getSelfAlliance()
    local isOpen = acAllianceDinnerVoApi:checkDinnerOpen()
    local dinnerLv = acAllianceDinnerVoApi:getDinnerLv()
    local aRole
    if selfAlliance then
        aRole = tonumber(selfAlliance.role)
    end
    -- banner
    local bannerBg = G_addSp_noPlist(prepareBg, "public/acAllianceDinner/ac_ADinner_banner.jpg", ccp(G_SW/2, G_SH-75), {anchorCcp=ccp(0.5, 1), childNum=1, scale=1})
    -- 底图
    local botBgY = 755
    local botBgStr = "public/acAllianceDinner/ac_ADinner_bkg_lv1.jpg"
    if dinnerLv > 1 then
        botBgStr = "public/acAllianceDinner/ac_ADinner_bkg_lv"..dinnerLv..".jpg"
    end
    local botBg = G_addSp_noPlist(prepareBg, botBgStr, ccp(G_SW/2, botBgY), {anchorCcp=ccp(0.5, 1), childNum=2, scale=1})
    -- 开启宴会按钮
    local btnBg = G_addSp(prepareBg, ccp(G_SW/2, 90), "ac_ADinner_botBg.png", {anchorCcp=ccp(0.5, 1), childNum=2})
    local function openFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        -- 没加入军团
        if selfAlliance == nil then -- 没军团
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceDomain_war_sign_no_alliance"),28)
            do return end
        end

        -- 角色判断
        if isOpen == false then
            -- 今天已经开过了
            local acVo = acAllianceDinnerVoApi:getAcVo()
            local openFlag = acVo.startFlag
            if openFlag == 1 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_ADinner_lb_dinnerEnd"),28)
                do return end
            end

            if aRole == 1 or aRole == 2 then -- 开启宴会
                local function openCallBack()
                    self:refreshPrepareOpenContent()
                end
                acAllianceDinnerVoApi:openDinner(openCallBack)
            else
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_ADinner_tips_dinnerNotOpen"),28)
            end
        else -- 加入宴会
            self:enterDinner()
        end
    end
    local btnStr = getlocal("activity_ADinner_lb_btnEnter")
    local btnPic1, btnPic2 = "newUI_btn3.png", "newUI_btn3.png"
    if (aRole==1 or aRole==2) and isOpen == false then
        btnStr = getlocal("activity_ADinner_lb_btnOpen")
        btnPic1, btnPic2 = "newUI_btn1.png", "newUI_btn1.png"
    end
    local btnOpen = G_addBtn(btnBg, self.layerNum, ccp(G_getW(btnBg)/2, G_getH(btnBg)-55), btnStr, btnPic1, btnPic2, openFunc, {anchorCcp=ccp(0.5, 0.5)})
    if dinnerLv <= 0 then
        btnOpen:setEnabled(false)
    end
    self.btnOpen = btnOpen
    -- 宴会等级
    local dinnerLvLb = G_addLb(prepareBg, ccp(G_SW/2, btnBg:getPositionY() + 25), G_LV()..dinnerLv, G_getLS(20, 18), {anchorCcp=ccp(0.5, 0), childNum=3})
    self.dinnerLvLb = dinnerLvLb
    -- 描述
    local descLbView = G_addLabelView(prepareBg, self.layerNum, ccp(10, G_SH - G_is5x(320, 380)), CCSizeMake(305, 120), getlocal("activity_ADinner_tab3_desc"), {fontsize=G_getLS(20,16), fColor=ccc3(234, 214, 184), lbType="left", childNum=2, verticalTextAlignment=kCCVerticalTextAlignmentTop})

    -- i
    G_addInfoBtn(prepareBg, self.layerNum, ccp(G_SW - 30, G_SH-182), 6, "ac_ADinner_tab3_info", {childNum=12, anchorCcp=ccp(0.5, 0.5), paramTb={{}, {acAllianceDinnerVoApi:getAcCfg("dinnerDuration")/3600}, {acAllianceDinnerVoApi:getAcCfg("donateNums"), acAllianceDinnerVoApi:getAcCfg("foodList")["f1"].add}, {}, {}, {acAllianceDinnerVoApi:getAcCfg("setTimeLimit")}}})

    -- 奖励预览
    self:showRewardContent(botBg)
    
    self.showPrepareFlag = true
end

function acAllianceDinnerTab3:showRewardContent(parent)
    local acVo = acAllianceDinnerVoApi:getAcVo()
    local preTime = acVo.presetTime -- 预设时间
    local lbStr = getlocal("activity_ADinner_lb_noPresetTime")
    local dinnerOpenTime = acAllianceDinnerVoApi:getDinnerOpenTime()
    local dinnerEndTime = acAllianceDinnerVoApi:getDinnerEndTime()
    local dinnerLv = acAllianceDinnerVoApi:getDinnerLv()

    if acAllianceDinnerVoApi:checkDinnerOpen() == true then -- 已经开始了
        local leftTime = dinnerEndTime - base.serverTime
        local timeStr = GetTimeStrForFleetSlot(leftTime)
        lbStr = getlocal("activity_ADinner_lb_endTips", {timeStr})
    else
        if dinnerOpenTime > 0 and base.serverTime > dinnerEndTime and G_isToday(dinnerOpenTime) == true then -- 已经结束了
            lbStr = getlocal("activity_ADinner_lb_dinnerEnd")
        elseif dinnerOpenTime == 0 then -- 没开始呢
            if preTime and preTime[1] and preTime[2] then
                lbStr = getlocal("activity_ADinner_lb_openTips",{preTime[1] == 0 and "00" or preTime[1], preTime[2] == 0 and "00" or preTime[2]})
            end
        end
    end
    self.tipsLb = G_addWrapLb(parent, ccp(10, G_getH(parent) - 15), lbStr, G_getLS(20,18), 300 , {anchorCcp=ccp(0, 1), lbType="left", fColor = ccc3(234, 214, 184)})
    -- 宴会开始时间的通知界面
    local selfAlliance=allianceVoApi:getSelfAlliance()
    local aRole
    if selfAlliance then
        aRole = tonumber(selfAlliance.role)
    end

    local function showPresetTimeSD()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        -- 没加入军团
        if selfAlliance == nil then -- 没军团
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceDomain_war_sign_no_alliance"),28)
            do return end
        end

        local function showPresetTime()
            acAllianceDinnerVoApi:showOpenTimeSD(self.layerNum+1)
        end

        if aRole == 1 or aRole == 2 then
            -- 设置开启时间的弹板
            showPresetTime()
        else
            local acVo = acAllianceDinnerVoApi:getAcVo()
            local preTime = acVo.presetTime -- 预设时间
            if preTime and preTime[1] and preTime[2] then
                showPresetTime()
            else
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_ADinner_lb_noPresetTime"),28)
                do return end
            end
        end
    end
    local tipsBtn = G_addBtn(parent, self.layerNum, ccp(320, G_getH(parent)-35), "", "new_info_btn.png","new_info_btn_down.png", showPresetTimeSD, {anchorCcp=ccp(0, 0.5)})

    -- 奖励预览
    local proList = acAllianceDinnerVoApi:getAcCfg("progressList")
    local bgW = 250
    local bgH = 213
    local bgInterval = 5
    local bgX = G_SW - 5
    local lbX = 10

    for k, v in pairs(proList) do
        local bgY = G_getH(parent) - 2 - (k-1) * (bgInterval + bgH)
        -- 背景
        local bgStr = "ac_ADinner_commonBg.png"
        if dinnerLv == v.lv then
            bgStr = "ac_ADinner_superBg.png"
        end
        local rBg = G_addSp(parent, ccp(bgX, bgY), bgStr, {anchorCcp=ccp(1, 1), childNum=1})
        local lvLb = G_addLb(rBg, ccp(lbX, G_getH(rBg)-10), getlocal("activity_ADinner_lb_lvTitle", {v.lv}), G_getLS(20, 18), {anchorCcp=ccp(0, 1), childNum=1})
        local scheduleLb = G_addWrapLb(rBg, ccp(lbX, lvLb:getPositionY()-G_getH(lvLb)-3), getlocal("activity_ADinner_lb_needSchedule", {v.progress}), G_getLS(20, 18), 230 , {anchorCcp=ccp(0, 1), lbType="left", fColor = ccc3(77, 192, 255)})
        local rTitleLb = G_addLb(rBg, ccp(lbX, 100), getlocal("activity_ADinner_lb_rewardPreview"), G_getLS(20, 18), {anchorCcp=ccp(0, 1), childNum=1})

        local poolKey = v.pool
        local rCfg = acAllianceDinnerVoApi:getAcCfg(poolKey)
        local rTb = FormatItem(rCfg, nil, true)

        self:addRTv(rBg, rTb)
    end
end

-- 横向滑动的奖励TV
function acAllianceDinnerTab3:addRTv(parent, rewards)
    local iconSize = 55
    local bgSize = 55
    local spaceW = 15
    local tvH = 75

    local rewardTv
    local function eventHandler(handler, fn, index, cel)
        if fn == "numberOfCellsInTableView" then
            return 1
        elseif fn == "tableCellSizeForIndex" then
            local rewardCount = SizeOfTable(rewards)
            local tmpSize = CCSizeMake(rewardCount * (bgSize + spaceW) + 10, tvH)
            return tmpSize
        elseif fn == "tableCellAtIndex" then
            local cell = CCTableViewCell:new()
            cell:autorelease()

            local function checkTvScroll()
                if rewardTv and rewardTv:getScrollEnable() == true and rewardTv:getIsScrolled() == false then
                    return true
                else
                    return false
                end
            end

            -- 奖励图标
            if rewards then
                for k, item in pairs(rewards) do
                    local icon, iconScale = G_getItemIcon(item, iconSize, true, self.layerNum, checkTvScroll, nil,nil,nil,nil,nil,bgSize)
                    icon:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
                    icon:setAnchorPoint(ccp(0.5, 0.5))
                    icon:setPosition(ccp((k - 1) * (bgSize + spaceW) + bgSize/2 + 5, tvH/2))
                    cell:addChild(icon)
                    if item.type == "p" then
                        G_showPropDetail2(item.key,icon,nil,nil,self.layerNum+1,88,-326)
                    end
            
                    local numLabel = GetTTFLabel("x"..FormatNumber(item.num), 20/iconScale)
                    numLabel:setAnchorPoint(ccp(1, 0))
                    numLabel:setPosition(icon:getContentSize().width - 10, 5)
                    icon:addChild(numLabel, 1)
                end
            end

            return cell
        elseif fn == "ccTouchBegan" then
            return true
        elseif fn == "ccTouchMoved" then
        elseif fn == "ccTouchEnded" then
        end
    end
    local function callback(...)
        return eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callback)
    rewardTv = LuaCCTableView:createHorizontalWithEventHandler(hd, CCSizeMake(G_getW(parent), tvH), nil)
    rewardTv:setPosition(ccp(0, 0))
    rewardTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 5)
    parent:addChild(rewardTv, 2)
    rewardTv:setMaxDisToBottomOrTop(50)
end

-- 进入宴会
function acAllianceDinnerTab3:enterDinner()
    -- 宴会结束了
    local dinnerOpenTime = acAllianceDinnerVoApi:getDinnerOpenTime()
    local dinnerEndTime = acAllianceDinnerVoApi:getDinnerEndTime()
    if G_isToday(dinnerOpenTime) == true and base.serverTime >= dinnerEndTime then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_ADinner_lb_dinnerEnd"),28)
        do return end
    end

    -- 自己的捐献进度没到指定值
    local selfDonateSchedule = acAllianceDinnerVoApi:getSelfDonateSchedule()
    local needSchedule = acAllianceDinnerVoApi:getAcCfg("donateNums")
    if selfDonateSchedule < needSchedule then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_ADinner_tips_donateNotEnough",{needSchedule, selfDonateSchedule}),28)
        do return end
    end

    local function enterCallBack()
        self.enterFlag = true
        self:removePrepare()
        self:showDinnerMain()

        -- 进入宴会的广播
        acAllianceDinnerVoApi:sendBroadcastMsg(181)
    end
    local vo = acAllianceDinnerVoApi:getAcVo()
    if vo == nil then
        do return end
    end
    if vo.joinFlag and vo.joinFlag == 1 then
        enterCallBack()
    else
        acAllianceDinnerVoApi:enterDinner(enterCallBack)
    end
end

-- 宴会准备相关部分的显示与隐藏
function acAllianceDinnerTab3:showPrepare()
    if self.prepareBg and tolua.cast(self.prepareBg, "LuaCCScale9Sprite") then
        self.prepareBg:setPositionX(0)
    end
end

function acAllianceDinnerTab3:hidePrepare()
    if self.prepareBg and tolua.cast(self.prepareBg, "LuaCCScale9Sprite") then
        self.prepareBg:setPositionX(99999)
    end
end

function acAllianceDinnerTab3:removePrepare()
    if self.prepareBg and tolua.cast(self.prepareBg, "LuaCCScale9Sprite") then
        self.btnOpen = nil
        self.prepareBg:removeFromParentAndCleanup(true)
        self.prepareBg = nil
    end
    self.showPrepareFlag = false
end
----------------------------------------------------------------
-- 宴会开启的展示部分
function acAllianceDinnerTab3:refreshOpenContent()
    if self.openBg and tolua.cast(self.openBg, "LuaCCScale9Sprite") then
        self.openBg:removeFromParentAndCleanup(true)
        self.openBg = nil
    end
    local openBg = G_addScale9Sp(self.bgLayer, ccp(99999, 0), "BlackAlphaBg.png", CCRect(10,10,1,1), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0, 0), childNum=3, opacity=0})
    self.openBg = openBg

    if acAllianceDinnerVoApi:checkDinnerOpen() == true and self.enterFlag == true then
        openBg:setPositionX(0)
    end

    -- i
    G_addInfoBtn(openBg, self.layerNum, ccp(G_SW - 30, G_SH-182), 5, "ac_ADinner_tab3_2_info", {childNum=12, anchorCcp=ccp(0.5, 0.5), paramTb={{acAllianceDinnerVoApi:getAcCfg("eatDinnerCd")}, {acAllianceDinnerVoApi:getAcCfg("eatDinnerLimit")}, {acAllianceDinnerVoApi:getAcCfg("cheersLimit")}, {}, {acAllianceDinnerVoApi:getAcCfg("cheersWaitTime"), acAllianceDinnerVoApi:getAcCfg("cheersCd")}}})

    -- 装饰背景
    local decorationBg = G_addSp_noPlist(openBg, "public/acAllianceDinner/ac_ADinner_bkg2.jpg", ccp(G_SW/2, G_SH-75), {anchorCcp=ccp(0.5, 1), childNum=1, scale=1})
    self.decorationBg = decorationBg
    -- 申请碰杯和被申请碰杯的部分
    self:refreshReqTips()

    -- 上次吃菜的时间
    local vo = acAllianceDinnerVoApi:getAcVo()
    local selfDonateSchedule = acAllianceDinnerVoApi:getSelfDonateSchedule()
    local needSchedule = acAllianceDinnerVoApi:getAcCfg("donateNums")

    -- 向别人申请碰杯的入口按钮
    local btnBg = G_addSp(openBg, ccp(G_SW/2, 90), "ac_ADinner_botBg.png", {anchorCcp=ccp(0.5, 1), childNum=2})
    local function cheerFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local acVo = acAllianceDinnerVoApi:getAcVo()
        local cheerToOther -- 向别人的申请
        -- local cheerNeedResponse -- 别人向自己发出的申请
        if acVo then
            cheerToOther = acVo.cheerTo
            -- cheerNeedResponse = acVo.cheerNeedResponse
        end
        -- 自己当前有向别人碰杯的申请
        if cheerToOther ~= nil and cheerToOther.et > base.serverTime then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_ADinner_lb_cheeringTips"),28)
            do return end
        end

        -- 有别人向自己发出的申请
        -- if cheerNeedResponse ~= nil and cheerNeedResponse.et > base.serverTime then
        --     smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_ADinner_lb_cheerNeedResponse"),28)
        --     do return end
        -- end

        -- 向其他人申请碰杯的列表界面
        local function callFunc()
            -- 刷新碰杯申请的展示部分
            self:refreshReqTips()
        end
        acAllianceDinnerVoApi:showOpenMembersSD(callFunc, self.layerNum+1)
    end
    local btnStr = getlocal("activity_ADinner_lb_btnCheer")
    local btnCheer = G_addBtn(btnBg, self.layerNum, ccp(G_getW(btnBg)/2, G_getH(btnBg)-55), btnStr, "newUI_btn1.png", "newUI_btn1.png", cheerFunc, {anchorCcp=ccp(0.5, 0.5)})

    -- 通知展示
    local tvY = G_SH - 470
    local tvH = 260
    self.cellH = 50
    self.noticeTvH = tvH
    self.noticeInfo = acAllianceDinnerVoApi:getMsgTb()
    local function callBack(...)
        return self:eventHandlerNotice(...)
    end
    local hd=LuaEventHandler:createHandler(callBack)
    self.noticeTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW, tvH),nil)
    self.noticeTv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    self.noticeTv:setAnchorPoint(ccp(0,0))
    self.noticeTv:setPosition(ccp(0, tvY))
    self.openBg:addChild(self.noticeTv,3)

    local len = SizeOfTable(self.noticeInfo)
    local recordPoint = self.noticeTv:getRecordPoint()
    if (self.cellH+5) * len >= self.noticeTvH then
        recordPoint.y=0
        self.noticeTv:recoverToRecordPoint(recordPoint)
    end

    -- 宴会结束时间倒计时
    local endTipsBg = G_addScale9Sp(self.openBg, ccp(G_SW/2, G_SH-210), "ac_ADinner_timeBg.png", CCRect(45,24,1,1), CCSizeMake(G_SW-10, 56), {anchorCcp=ccp(0.5, 0), childNum=4})
    local decorationSp = G_addSp(endTipsBg, getCenterPoint(endTipsBg), "ac_ADinner_timeDecoration.png", {anchorCcp=ccp(0.5, 0.5), childNum=1})
    local eatIcon = G_addSp(endTipsBg, ccp(235, G_getH(endTipsBg)/2), "ac_ADinner_eatIcon.png", {anchorCcp=ccp(0.5, 0.5), childNum=2})
    local dinnerEndTime = acAllianceDinnerVoApi:getDinnerEndTime()
    local leftEatTime = math.max(0, dinnerEndTime - base.serverTime)
    local timeTickStr = GetTimeStrForFleetSlot(leftEatTime)
    self.timeTickLb = G_addLb(decorationSp, getCenterPoint(decorationSp), timeTickStr, G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=1})
end

function acAllianceDinnerTab3:eventHandlerNotice(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize=CCSizeMake(G_SW, (self.cellH+5)*SizeOfTable(self.noticeInfo))
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()        

        local cellHight = (self.cellH+5)*SizeOfTable(self.noticeInfo)
        local beginY = cellHight
        for k, v in pairs(self.noticeInfo) do
            local msgVo = self.noticeInfo[k]
            if msgVo then
                local msgStr = msgVo.content
                local mType = msgVo.mType
                local params = msgVo.params
        
                local msgLb = G_addWrapLb(cell, ccp(10, beginY), msgStr, G_getLS(22, 20), G_SW-20, {anchorCcp=ccp(0, 1), lbType="left"})
                if mType == 180 and params.isBigReward == 1 then
                    msgLb:setColor(ccc3(222, 212, 190))
                end

                beginY = beginY - self.cellH - 5
            end
        end

		return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
       
    end
end

-- 刷新通知消息
function acAllianceDinnerTab3:reloadNoticeData()
    if self.noticeTv and tolua.cast(self.noticeTv, "LuaCCTableView") then
        -- local lenBefore = SizeOfTable(self.noticeInfo)
        self.noticeInfo = acAllianceDinnerVoApi:getMsgTb()
        -- local lenAfter = SizeOfTable(self.noticeInfo)
        -- local addH = (self.cellH+5) * (lenAfter-lenBefore)
        -- local recordPoint = self.noticeTv:getRecordPoint()
        -- if (self.cellH+5) * lenAfter >= self.noticeTvH then
        --     recordPoint.y=recordPoint.y-addH
        --     self.noticeTv:reloadData()
        --     self.noticeTv:recoverToRecordPoint(recordPoint)
        -- else
        --     self.noticeTv:reloadData()
        -- end

        local len = SizeOfTable(self.noticeInfo)
        local recordPoint = self.noticeTv:getRecordPoint()
        if (self.cellH+5) * len >= self.noticeTvH then
            recordPoint.y=0
        end
        self.noticeTv:reloadData()
        if (self.cellH+5) * len >= self.noticeTvH then
            self.noticeTv:recoverToRecordPoint(recordPoint)
        end
    end
end

-- 碰杯申请的提示部分
function acAllianceDinnerTab3:refreshReqTips()

    local bgX = 95
    local lbX = 85
    local proX = lbX + 115
    local proY = 25
    local acVo = acAllianceDinnerVoApi:getAcVo()
    local cheerToOther -- 向别人的申请
    local cheerToSelf -- 别人向自己发出的申请
    local reqLastTime = acAllianceDinnerVoApi:getAcCfg("cheersWaitTime") -- 请求持续时间
    if acVo and acVo.cheerTo then
        cheerToOther = acVo.cheerTo
    end

    if acVo and acVo.cheerNeedResponse then -- 别人向自己发起的申请
        cheerToSelf = acVo.cheerNeedResponse
    end

    if self.bgCheerTo and tolua.cast(self.bgCheerTo, "LuaCCScale9Sprite") then
        self.bgCheerTo:removeFromParentAndCleanup(true)
        self.bgCheerTo = nil
    end

    if self.bgCheerToSelf and tolua.cast(self.bgCheerToSelf, "LuaCCScale9Sprite") then
        self.bgCheerToSelf:removeFromParentAndCleanup(true)
        self.bgCheerToSelf = nil
    end

    -- 自己发出的请求
    if cheerToOther and cheerToOther.et and base.serverTime < cheerToOther.et then
        local leftTimeCheer1 = cheerToOther.et - base.serverTime
        if leftTimeCheer1 >= 0 then
            local bgCheerTo = G_addSp(self.cheerInfoBg, ccp(bgX, G_getH(self.cheerInfoBg)), "ac_ADinner_tipsBg.png", {anchorCcp=ccp(0, 1), childNum=4})
            self.bgCheerTo = bgCheerTo    
            local lbCheerTo = G_addLb(bgCheerTo, ccp(lbX, 37), getlocal("activity_ADinner_lb_cheerTips2", {cheerToOther.nickname}), G_getLS(20, 18), {anchorCcp=ccp(0, 0), childNum=4})
    
            -- 进度条
            AddProgramTimer(bgCheerTo,ccp(proX,proY),11,22,"","ac_ADinner_barGreenBg.png","ac_ADinner_barGreen.png",33)
            self.progressCheerTo = tolua.cast(bgCheerTo:getChildByTag(11),"CCProgressTimer")
            self.progressCheerTo:setPercentage((reqLastTime-leftTimeCheer1)/reqLastTime*100)
        end
    end

    -- 别人向自己发出的请求
    if cheerToSelf and cheerToSelf.et and base.serverTime < cheerToSelf.et then
        local leftTimeCheer2 = cheerToSelf.et - base.serverTime
        local fromName = cheerToSelf.nickname
        if leftTimeCheer2 >= 0 then
            local bgCheerToSelf = G_addSp(self.cheerInfoBg, ccp(bgX, G_getH(self.cheerInfoBg) - 90), "ac_ADinner_tipsBg.png", {anchorCcp=ccp(0, 1), childNum=1})
            self.bgCheerToSelf = bgCheerToSelf
            local cheerToSelfUid = cheerToSelf.uid
    
            local lbCheerToSelf = G_addLb(bgCheerToSelf, ccp(lbX, 37), getlocal("activity_ADinner_lb_cheerTips1", {cheerToSelf.nickname}), G_getLS(20, 18), {anchorCcp=ccp(0, 0), childNum=3})
    
            --同意按钮
            local btnX = 460
            local btnY = G_getH(bgCheerToSelf)/2

            local function agreeCheer()
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)

                self:agreeCheerReq(cheerToSelfUid, fromName)
            end
            local btnAgreeBtn = G_addBtn(bgCheerToSelf, self.layerNum, ccp(btnX, btnY), "", "newUI_btn6.png", "newUI_btn6.png", agreeCheer, {anchorCcp=ccp(0.5, 0.5), childNum=2, touchNum=2})
            btnAgreeBtn:setScaleX(120/G_getW(btnAgreeBtn))
            btnAgreeBtn:setScaleY(40/G_getH(btnAgreeBtn))
            local agreeLb = G_addLb(bgCheerToSelf, ccp(btnX, btnY), getlocal("agreeTTF"), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=3})

            -- 进度条
            AddProgramTimer(bgCheerToSelf,ccp(proX,proY),33,44,"","ac_ADinner_barGreenBg.png","ac_ADinner_barGreen.png",33)
            self.progressCheerToSelf = tolua.cast(bgCheerToSelf:getChildByTag(33),"CCProgressTimer")
            self.progressCheerToSelf:setPercentage((reqLastTime-leftTimeCheer2)/reqLastTime*100)
        end
    end
    
end

function acAllianceDinnerTab3:agreeCheerReq(uid, fromName)
    local function reqCallFunc()
        self:addCheerEff()
        self:refreshReqTips()
    end
    acAllianceDinnerVoApi:agreeCheerReq(uid, reqCallFunc, fromName)
end

-- 碰杯成功特效
function acAllianceDinnerTab3:addCheerEff()
    if self.cheerEffBg and tolua.cast(self.cheerEffBg, "LuaCCScale9Sprite") then
        self.cheerEffBg:removeFromParentAndCleanup(true)
        self.cheerEffBg = nil
    end
    local cheerEffBg = G_addScale9Sp(self.openBg, getCenterPoint(self.openBg), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0.5, 0.5), childNum=5, opacity=0})
    self.cheerEffBg = cheerEffBg
    local effSpeed= 0.1

    local function cheerEnd()
        if self.cheerEffBg and tolua.cast(self.cheerEffBg, "LuaCCScale9Sprite") then
            self.cheerEffBg:removeFromParentAndCleanup(true)
            self.cheerEffBg = nil
        end
    end

    -- 左侧杯子
    local leftCupSp = G_addSp(cheerEffBg, ccp(61, G_SH/2), "ac_aDinner_leftCup.png", {anchorCcp=ccp(0.5, 0.5), childNum=1})
    local function cupEffLeft()
        G_addOneEff(leftCupSp, getCenterPoint(leftCupSp), 9, "ac_aDinner_cupLeftEff_", {startIdx=0, isOne=true,delay=0.1, childNum=2, blendInfo={GL_SRC_ALPHA,GL_ONE}, anchorCcp=ccp(0.5, 0.5), scale=2.0})
    end
    local function leftShowEnd()
        if leftCupSp and tolua.cast(leftCupSp, "CCSprite") then
            leftCupSp:removeFromParentAndCleanup(true)
        end
    end
    leftCupSp:setOpacity(0)

    local moveLeft1 = CCMoveTo:create(effSpeed * 9, ccp(248, G_SH/2))
    local fadeLeft1 = CCFadeTo:create(effSpeed * 9, 255)
    local moveLeft2 = CCMoveTo:create(effSpeed * 3, ccp(235, G_SH/2))
    local delayLeft = CCDelayTime:create(effSpeed * 18)
    local fadeLeft2 = CCFadeTo:create(effSpeed * 9, 0)
    local leftSpawn1 = G_getActionSpawn({moveLeft1, fadeLeft1})
    leftCupSp:runAction(G_getActionSequence({leftSpawn1, CCCallFunc:create(cupEffLeft), moveLeft2, delayLeft, fadeLeft2, CCCallFunc:create(leftShowEnd)}))
    G_setBlendFunc(leftCupSp, GL_SRC_ALPHA, GL_ONE)
    -- 右侧杯子
    local rightCupSp = G_addSp(cheerEffBg, ccp(583, G_SH/2), "ac_aDinner_rightCup.png", {anchorCcp=ccp(0.5, 0.5), childNum=1})
    local function cupEffRight()
        G_addOneEff(rightCupSp, getCenterPoint(rightCupSp), 9, "ac_aDinner_cupRightEff_", {startIdx=0, isOne=true,delay=0.1, childNum=2, blendInfo={GL_SRC_ALPHA,GL_ONE}, anchorCcp=ccp(0.5, 0.5), scale=2.0})
    end
    local function rightShowEnd()
        if rightCupSp and tolua.cast(rightCupSp, "CCSprite") then
            rightCupSp:removeFromParentAndCleanup(true)
        end
    end
    rightCupSp:setOpacity(0)

    local moveRight1 = CCMoveTo:create(effSpeed * 9, ccp(356, G_SH/2))
    local fadeRight1 = CCFadeTo:create(effSpeed * 9, 255)
    local moveRight2 = CCMoveTo:create(effSpeed * 3, ccp(366, G_SH/2))
    local delayRight = CCDelayTime:create(effSpeed * 18)
    local fadeRight2 = CCFadeTo:create(effSpeed * 9, 0)
    local rightSpawn1 = G_getActionSpawn({moveRight1, fadeRight1})
    rightCupSp:runAction(G_getActionSequence({rightSpawn1, CCCallFunc:create(cupEffRight), moveRight2, delayRight, fadeRight2, CCCallFunc:create(rightShowEnd)}))
    G_setBlendFunc(rightCupSp, GL_SRC_ALPHA, GL_ONE)

    -- 酒花特效
    local wineEffSp
    local animArr=CCArray:create()
    local frame
    for i=0, 9 do
        frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("ac_aDinner_wineShakeEff_"..i..".png")
        if frame then
           animArr:addObject(frame)
        end
    end
    wineEffSp = CCSprite:createWithSpriteFrameName("ac_aDinner_wineShakeEff_0.png")
    wineEffSp:setAnchorPoint(ccp(0.5,0.5))
    wineEffSp:setPosition(ccp(G_SW/2, G_SH/2 + 90))
    wineEffSp:setScale(2.0)
    cheerEffBg:addChild(wineEffSp, 3)
    local animation=CCAnimation:createWithSpriteFrames(animArr)
    animation:setDelayPerUnit(0.1)
    wineEffSp:runAction(G_getActionSequence({CCDelayTime:create(effSpeed * 9), CCAnimate:create(animation), CCCallFunc:create(cheerEnd)}))
end

-- 申请提示的进度值刷新
function acAllianceDinnerTab3:updatePro()
    local acVo = acAllianceDinnerVoApi:getAcVo()
    local cheerToOther -- 向别人的申请
    local cheerToSelf -- 别人向自己发出的申请
    local reqLastTime = acAllianceDinnerVoApi:getAcCfg("cheersWaitTime") -- 请求持续时间
    if acVo then
        cheerToOther = acVo.cheerTo
        cheerToSelf = acVo.cheerNeedResponse
    end

    -- 向别人申请的
    if cheerToOther and cheerToOther.et and base.serverTime <= cheerToOther.et then
        local leftTimeCheer1 = cheerToOther.et - base.serverTime
        if leftTimeCheer1 > 0 then
            if progressCheerTo and tolua.cast(self.progressCheerTo,"CCProgressTimer") then
                self.progressCheerTo:setPercentage((reqLastTime-leftTimeCheer1)/reqLastTime*100)
            else
                self:refreshReqTips()
            end
        else
            if self.bgCheerTo and tolua.cast(self.bgCheerTo, "LuaCCScale9Sprite") then
                self.bgCheerTo:removeFromParentAndCleanup(true)
                self.bgCheerTo = nil
            end
        end
    end

    -- 别人向自己申请的
    if cheerToSelf and cheerToSelf.et and base.serverTime <= cheerToSelf.et then
        local leftTimeCheer2 = cheerToSelf.et - base.serverTime
        if leftTimeCheer2 > 0 then
            if self.progressCheerToSelf and tolua.cast(self.progressCheerToSelf,"CCProgressTimer") then
                self.progressCheerToSelf:setPercentage((reqLastTime-leftTimeCheer2)/reqLastTime*100)
            else
                self:refreshReqTips()
            end
        else
            if self.bgCheerToSelf and tolua.cast(self.bgCheerToSelf, "LuaCCScale9Sprite") then
                self.bgCheerToSelf:removeFromParentAndCleanup(true)
                self.bgCheerToSelf = nil
            end
        end
    end
end

-- 料理展示部分
function acAllianceDinnerTab3:refreshDinnerContent()
    if self.dinnerBg and tolua.cast(self.dinnerBg, "LuaCCScale9Sprite") then
        self.dinnerBg:removeFromParentAndCleanup(true)
        self.dinnerBg = nil
    end
    local dinnerBg = G_addScale9Sp(self.bgLayer, ccp(99999, G_is5x(G_SH-1030, 105)), "BlackAlphaBg.png", CCRect(10,10,1,1), CCSizeMake(G_SW, 350), {anchorCcp=ccp(0.5, 0), childNum=5, opacity=0})
    self.dinnerBg = dinnerBg

    if acAllianceDinnerVoApi:checkDinnerOpen() == true and self.enterFlag == true then
        dinnerBg:setPositionX(G_SW/2)
    end

    local vo=acAllianceDinnerVoApi:getAcVo()
    local eatLimit = acAllianceDinnerVoApi:getAcCfg("eatDinnerLimit") -- 食用次数上限
    local cdTime = acAllianceDinnerVoApi:getAcCfg("eatDinnerCd") -- 用餐CD
    if self.lastEatTime and self.lastEatTime > 0 and base.serverTime < (self.lastEatTime + cdTime) then -- cd时间没到
    elseif vo.eatTimes >= eatLimit then -- 已经吃到上限了
    else
        self.refreshDinnerEnd = true
    end

    -- 盖子
    self.coverSp = G_addSp(dinnerBg, ccp(G_getW(dinnerBg)/2, 50), "ac_ADinner_preparing.png", {anchorCcp=ccp(0.5, 0), childNum=2, scale=1})
    self.coverSp:setOpacity(0)
    -- 烟雾效果
    local smokeEffSp = G_addOneEff(dinnerBg, ccp(G_getW(dinnerBg)/2, 50), 9, "ac_aDinner_smokeEff_", {startIdx=0, isOne=false,delay=0.1, childNum=3, blendInfo={GL_SRC_ALPHA,GL_ONE}, anchorCcp=ccp(0.5, 0), scale=2.0})
    smokeEffSp:setOpacity(255)

    -- 提示的光效
    local tipsEffSp = G_addOneEff(self.dinnerBg, ccp(G_getW(self.dinnerBg)/2, 50 + G_getH(self.coverSp)/2), 9, "ac_aDinner_cookEndEff_", {startIdx=0, delay=0.1, childNum=3, blendInfo={GL_SRC_ALPHA,GL_ONE}, anchorCcp=ccp(0.5, 0.5), scale=2.0})
    tipsEffSp:setOpacity(0)
    self.tipsEffSp = tipsEffSp

    -- 提示文字
    local cdLeftTime = 0
    if self.lastEatTime > 0 then
        cdLeftTime = self.lastEatTime + cdTime - base.serverTime
    end
    local timeStr = ""
    if cdLeftTime > 0 then
        timeStr = getlocal("activity_ADinner_lb_foodPrepareCD", {GetTimeStrWithMinUnit(cdLeftTime)})
        self.coverSp:setOpacity(255)
        smokeEffSp:setOpacity(0)
        tipsEffSp:setOpacity(255)
    end

    self.timeTipsLb = G_addLb(dinnerBg, ccp(G_getW(dinnerBg)/2, 0), timeStr, G_getLS(20, 18), {anchorCcp=ccp(0.5, 0), childNum=2})
    -- cd进度条
    if cdLeftTime > 0 and eatLimit > vo.eatTimes then
        AddProgramTimer(dinnerBg,ccp(G_getW(dinnerBg)/2, 37),55,66,"","ac_ADinner_barYellowBg.png","ac_ADinner_barYellow.png",33)
        self.progressDinnerCd = tolua.cast(dinnerBg:getChildByTag(55),"CCProgressTimer")
        self.progressDinnerCd:setPercentage((cdTime-cdLeftTime)/cdTime*100)
    end

    if vo.eatTimes >= eatLimit then -- 吃到上限了
        self.coverSp:setOpacity(255)
        smokeEffSp:setOpacity(0)
        tipsEffSp:setOpacity(0)
    end
end

function acAllianceDinnerTab3:eatFunc()
    local function reqCallFunc(reward)
        self:addEatEff(reward)
    end
    acAllianceDinnerVoApi:eatFood(self.foodID, reqCallFunc)
end

-- 添加需要展示的料理图片
function acAllianceDinnerTab3:addDishPic()
    if self.dishSp and tolua.cast(self.dishSp, "LuaCCSprite") then
        self.dishSp:removeFromParentAndCleanup(true)
        self.dishSp = nil
    end
    local cdTime = acAllianceDinnerVoApi:getAcCfg("eatDinnerCd") -- 用餐CD
    local eatLimit = acAllianceDinnerVoApi:getAcCfg("eatDinnerLimit") -- 食用次数上限
    local foodID = "f"..math.random(4)
    local dinnerPic = acAllianceDinnerVoApi:getFoodPic(foodID)
    self.foodID = foodID
    local function dinnerTouch()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        -- 没军团
        local selfAlliance=allianceVoApi:getSelfAlliance()
        if selfAlliance == nil then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceDomain_war_sign_no_alliance"),28)
            do return end
        end

        local vo=acAllianceDinnerVoApi:getAcVo()

        if vo.eatTimes >= eatLimit then -- 吃的次数达到上限
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_ADinner_tips_eatGetLimit"),28)
            do return end
        elseif vo.lastEatTime > 0 and base.serverTime < vo.lastEatTime + cdTime then  -- cd没结束
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_ADinner_tips_foodPreparing"),28)
            do return end
        elseif vo.lastEatTime == 0 and base.serverTime < self.lastEatTime + cdTime then -- 第一次吃
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_ADinner_tips_foodPreparing"),28)
            do return end
        else
            self:eatFunc()
        end
    end

    -- 菜的图片
    local dishSp = G_addSp(self.bgLayer, ccp(99999, 0), dinnerPic, {anchorCcp=ccp(0.5, 0.5), childNum=4, layerNum=self.layerNum, touchNum=1, callFun=dinnerTouch})
    dishSp:setPositionY(G_is5x(G_SH-1030, 105)+ 50 + G_getH(dishSp)/2)
    self.dishSp = dishSp

    if acAllianceDinnerVoApi:checkDinnerOpen() == true and self.enterFlag == true then
        dishSp:setPositionX(G_SW/2)
    end

    local vo=acAllianceDinnerVoApi:getAcVo()
    if self.lastEatTime and base.serverTime < self.lastEatTime + cdTime then
        self.dishSp:setOpacity(0)
    end
end

-- 吃料理的特效
function acAllianceDinnerTab3:addEatEff(reward)
    local function eatEffEnd()
        local vo = acAllianceDinnerVoApi:getAcVo()
        self.lastEatTime = vo.lastEatTime

        -- 刷新界面
        self:refreshDinnerContent()
        -- 奖励提示
        if reward then
            FormatItem2(reward, true, true)
        end
        if self.coverSp then
            self.coverSp:setOpacity(255)
        end

        self:addDishPic()
        self.dishSp:setOpacity(0)
    end
    G_addOneEff(self.dishSp, ccp(G_getW(self.dishSp)/2, G_getH(self.dishSp)/2 + 15), 14, "ac_aDinner_eatEff_", {startIdx=0, isOne=true, delay=0.1, childNum=2, blendInfo={GL_SRC_ALPHA,GL_ONE}, anchorCcp=ccp(0.5, 0.5), scale=2.0, callBack=eatEffEnd})
end


-- 料理烹饪完成的提示
function acAllianceDinnerTab3:cookEndEff()
    -- 盖子飞起来的动画
    local function showFly()
        local function eatEffEnd()
            -- 刷新界面
            self:refreshDinnerContent()
        end
        local beginPosX = self.coverSp:getPositionX()
        local beginPosY = self.coverSp:getPositionY()

        self.coverSp:setAnchorPoint(ccp(1, 0))
        self.coverSp:setPositionX(beginPosX + G_getW(self.coverSp)/2)

        local rotate = CCRotateBy:create(0.2, 60)
        local moveTo = CCMoveTo:create(0.2, ccp(beginPosX + G_getW(self.coverSp)/2, beginPosY + G_getH(self.coverSp)))
        local fadeTo = CCFadeTo:create(0.2, 0)
        local effSpawn = G_getActionSpawn({moveTo, fadeTo})

        self.coverSp:runAction(G_getActionSequence({rotate, effSpawn, CCCallFunc:create(eatEffEnd)}))

        -- 菜渐显
        local fadeTo_food = CCFadeTo:create(0.2, 255)
        self.dishSp:runAction(G_getActionSequence({fadeTo_food}))
    end
    showFly()
    self.tipsEffSp:setOpacity(0)
end

-- 进入宴会相关部分的显示与隐藏
function acAllianceDinnerTab3:showEnter()
    self:reloadNoticeData()
    if self.openBg and tolua.cast(self.openBg, "LuaCCScale9Sprite") then
        self.openBg:setPositionX(0)
    end
end

function acAllianceDinnerTab3:hideEnter()
    if self.openBg and tolua.cast(self.openBg, "LuaCCScale9Sprite") then
        self.openBg:setPositionX(99999)
    end
end

function acAllianceDinnerTab3:hideDinnerStatus()
    if self.dinnerBg and tolua.cast(self.dinnerBg, "LuaCCScale9Sprite") then
        self.dinnerBg:setPositionX(99999)
    end
end

function acAllianceDinnerTab3:showDinnerStatus()
    if self.dinnerBg and tolua.cast(self.dinnerBg, "LuaCCScale9Sprite") then
        self.dinnerBg:setPositionX(G_SW/2)
    end
end

function acAllianceDinnerTab3:hideFoodSp()
    if self.dishSp and tolua.cast(self.dishSp, "LuaCCSprite") then
        self.dishSp:setPositionX(99999)
    end
end

function acAllianceDinnerTab3:showFoodSp()
    if self.dishSp and tolua.cast(self.dishSp, "LuaCCSprite") then
        self.dishSp:setPositionX(G_SW/2)
    end
end

function acAllianceDinnerTab3:hideCheerInfo()
    if self.cheerInfoBg and tolua.cast(self.cheerInfoBg, "LuaCCScale9Sprite") then
        self.cheerInfoBg:setPositionX(99999)
    end

end

function acAllianceDinnerTab3:showCheerInfo()
    if self.cheerInfoBg and tolua.cast(self.cheerInfoBg, "LuaCCScale9Sprite") then
        self.cheerInfoBg:setPositionX(G_SW/2)
    end
end
----------------------------------------------------------------
-- 显示宴会主体信息
function acAllianceDinnerTab3:showDinnerMain()
    if self.enterFlag == true then
        self:showEnter()
        self:showDinnerStatus()
        self:showFoodSp()
        self:hidePrepare()
        self:showCheerInfo()
    end
end

-- 隐藏宴会主体信息
function acAllianceDinnerTab3:hideDinnerMain()
    self:hideEnter()
    self:hideDinnerStatus()
    self:hideFoodSp()
    self:showPrepare()
    self:hideCheerInfo()
end

function acAllianceDinnerTab3:tick()
    -- 活动结束了
    local vo=acAllianceDinnerVoApi:getAcVo()
    if vo == nil or (vo and activityVoApi:isStart(vo) == false) then
        do return end
    end

    local dinnerOpenFlag = acAllianceDinnerVoApi:checkDinnerOpen()

    if dinnerOpenFlag == true and self.enterFlag == true then
        self:showDinnerMain()
    else
        self:hideDinnerMain()
    end


    local preTime = vo.presetTime -- 预设时间
    local lbStr = getlocal("activity_ADinner_lb_noPresetTime")
    local dinnerOpenTime = acAllianceDinnerVoApi:getDinnerOpenTime()
    local dinnerEndTime = acAllianceDinnerVoApi:getDinnerEndTime()
    local dinnerLv = acAllianceDinnerVoApi:getDinnerLv()
    local leftTime = dinnerEndTime - base.serverTime
    if self.dinnerLvLb and tolua.cast(self.dinnerLvLb, "CCLabelTTF") then
        local dinnerLv = acAllianceDinnerVoApi:getDinnerLv()
        self.dinnerLvLb:setString(G_LV()..dinnerLv)
    end

    if self.tipsLb and tolua.cast(self.tipsLb, "CCLabelTTF") then
        if dinnerOpenFlag == true then -- 已经开始了
            local timeStr = GetTimeStrForFleetSlot(leftTime)
            lbStr = getlocal("activity_ADinner_lb_endTips", {timeStr})
        else
            if dinnerOpenTime > 0 and leftTime <= 0 and G_isToday(dinnerOpenTime) == true then -- 已经结束了
                lbStr = getlocal("activity_ADinner_lb_dinnerEnd")
            elseif dinnerOpenTime == 0 then -- 没开始呢
                if preTime and preTime[1] and preTime[2] then
                    lbStr = getlocal("activity_ADinner_lb_openTips",{preTime[1] == 0 and "00" or preTime[1], preTime[2] == 0 and "00" or preTime[2]})
                end
            end
        end

        if lbStr then
            self.tipsLb:setString(lbStr)
        end
    end

    if self.timeTickLb and tolua.cast(self.timeTickLb, "CCLabelTTF") and leftTime >= 0 then
        local timeTickStr = GetTimeStrForFleetSlot(leftTime)
        self.timeTickLb:setString(timeTickStr)
    end

    -- 按钮刷新
    if self.btnOpen and tolua.cast(self.btnOpen, "CCMenuItemSprite") and dinnerLv then
        self.btnOpen:setEnabled(dinnerLv > 0)
    end

    -- 宴会结束了
    if dinnerOpenFlag == false then
        if self.showPrepareFlag == false then
            self:refreshPrepareOpenContent()
        end
        self:hideDinnerMain()
        do return end
    end

    -- 碰杯申请的进度条提示
    self:updatePro()

    -- 刷新料理展示部分
    local cdTime = acAllianceDinnerVoApi:getAcCfg("eatDinnerCd") -- 用餐CD
    local eatLimit = acAllianceDinnerVoApi:getAcCfg("eatDinnerLimit") -- 食用次数上限

    if self.lastEatTime == 0 then
    elseif vo.eatTimes >= eatLimit then
        if self.timeTipsLb then
            self.timeTipsLb:setString("")
        end
    else
        local cdLeftTime = 0
        if self.lastEatTime and self.lastEatTime > 0 then
            cdLeftTime = self.lastEatTime + cdTime - base.serverTime
        end
        if cdLeftTime > 0 then
            local timeStr = getlocal("activity_ADinner_lb_foodPrepareCD", {GetTimeStrWithMinUnit(cdLeftTime)})
            self.timeTipsLb:setString(timeStr)
            -- 料理准备cd进度条
            if self.progressDinnerCd and tolua.cast(self.progressDinnerCd, "CCProgressTimer") then
                self.progressDinnerCd:setPercentage((cdTime-cdLeftTime)/cdTime*100)
            end
            self.refreshDinnerEnd = false
        elseif cdLeftTime <= 0 and self.refreshDinnerEnd == false then
            self:cookEndEff()
        end    
    end
end

function acAllianceDinnerTab3:refreshUI()
    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == true then
        self:refreshPrepareOpenContent()
        self:refreshOpenContent()
    end
end