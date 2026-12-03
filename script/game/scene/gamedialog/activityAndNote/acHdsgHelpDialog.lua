
acHdsgHelpDialog=commonDialog:new()

function acHdsgHelpDialog:new(layerNum)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.layerNum=layerNum
    self.redPointTb = {}

    G_ap("public/acJdgf/acJdgfImage")
    return nc
end

--设置对话框里的tableView
function acHdsgHelpDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    self.verStr = ""
    local acVo = acHdsgVoApi:getAcVo()
    if acVo and acVo.version > 1 then
        self.verStr = "_v"..acVo.version
    end


    local st1, et1 = acHdsgVoApi:getActiveDate()
    local activeTimeLb = G_addWrapLb(self.bgLayer, ccp(G_SW/2-100,G_SH-84), getlocal("activity_timeLabel"), G_getLS(20,18), 200, {anchorCcp=ccp(1,1), childNum=5, lbType="right", lbTypeV="bottom", fColor=G_newColorBlue1, isBold=true})
    G_addWrapLb(self.bgLayer, ccp(G_getPx(activeTimeLb)+10,G_getPy(activeTimeLb)-G_getH(activeTimeLb)/2), activityVoApi:getActivityTimeStr(st1, et1 - 1), G_getLS(20,18), 400, {anchorCcp=ccp(0,0.5), childNum=5, lbType="left", lbTypeV="top", isBold=true})
    
    local st2, et2 = acHdsgVoApi:getDisplayDate()
    local rewardTimeLb = G_addWrapLb(self.bgLayer, ccp(G_SW/2-100,G_getPy(activeTimeLb) - G_getH(activeTimeLb) - 3), getlocal("recRewardTime"), G_getLS(20,18), 200, {anchorCcp=ccp(1,1), childNum=5, lbType="right", lbTypeV="top", fColor=G_newColorBlue1, isBold=true})
    G_addWrapLb(self.bgLayer, ccp(G_getPx(activeTimeLb)+10,G_getPy(rewardTimeLb)-G_getH(rewardTimeLb)/2), activityVoApi:getActivityTimeStr(st2, et2), G_getLS(20,18), 400, {anchorCcp=ccp(0,0.5), childNum=5, lbType="left", lbTypeV="top", isBold=true})

    local banner = G_addSp_noPlist(self.bgLayer, "public/acHdsg/acHdsg_banner_1"..self.verStr..".png", ccp(G_SW/2,G_SH-80), {noTouch=true,anchorCcp=ccp(0.5,1), childNum=2})

    local function qwLbClick()
       self:close()
    end
    local qwLb = G_addLb(banner, ccp(G_getW(banner) - 36,18),getlocal("ac_hdsg_gotoFish"), G_getLS(20,18), {anchorCcp=ccp(1,0.5),fColor = ccc3(61,224,153)})
    G_labelAddUnderLine(qwLb,kCCTextAlignmentRight,ccc3(61,224,153))
    
    local touchSp = G_addScale9Sp(qwLb, ccp(G_getW(qwLb)/2,G_getH(qwLb)/2), "BlackBg.png",CCRect(4, 4, 2, 2), CCSizeMake(G_getW(qwLb), G_getH(qwLb)), {anchorCcp=ccp(0.5,0.5), childNum=1, layerNum=self.layerNum, touchNum=6, callFun=qwLbClick})
    touchSp:setVisible(false)

    local tipsLb = G_addWrapLb(banner, ccp(20,33),getlocal("ac_hdsg_helpTips"), G_getLS(20,16), 420, {lbType="left",lbTypeV="top",anchorCcp=ccp(0,0.5),fColor = ccc3(255,255,255)})

    local mapNum = G_addLb(banner, ccp(134,G_getH(banner) - 125), tostring(acHdsgVoApi:getZlLevel()), G_getLS(46,46), {anchorCcp=ccp(0.5,0.5),fColor = ccc3(255,254,203)})

    local levelLb = G_addWrapLb(banner, ccp(G_getPx(mapNum), G_getPy(mapNum)-67),getlocal("ac_hdsg_helpLv"), G_getLS(22,18), 260, {lbType="center",lbTypeV="top",anchorCcp=ccp(0.5,1)})

    local curScore, needScore = acHdsgVoApi:getZlLevelSchedule()
    local barStr = getlocal("ac_redbagback_lb3",{curScore,needScore})
    if curScore >= needScore then
        barStr = getlocal("donatePointMax")
    end
    local expBar = AddProgramTimer(banner,ccp(G_getPx(levelLb),G_getPy(levelLb)-G_getH(levelLb)-10),11,22,barStr,"acHdsg_helpBar1.png","acHdsg_helpBar2.png",33,nil,nil,nil,18)
    expBar:setPercentage(curScore/needScore*100)

    local scoreItem = acHdsgVoApi:getPropItemByCfgKey("sProp")
    G_addItem(banner, self.layerNum, ccp(G_getPx(expBar)-G_getW(expBar)/2-8,G_getPy(expBar)), 40, scoreItem, {anchorCcp=ccp(0,0.5),touchNum=7, isShowNum=false, isNoBg=true, childNum=3, isHideInfoPanelNum=true, isHideHasNum=1})
    
    local tabArr = {
        {sp = "ac_jdgf_zl_tab0.png", str = getlocal("RankScene_level"),pos = ccp(0,-4),color = ccc3(183,247,255)},
        {sp = "ac_jdgf_zl_tab1.png", str = getlocal("ac_yfqh_lb2_v2"),pos = ccp(74,-10),color = ccc3(255,255,255)},
        {sp = "ac_jdgf_zl_tab2.png", str = getlocal("ac_jdgf_zl_tab2"),pos = ccp(261,-10),color = ccc3(254,235,166)},
        {sp = "ac_jdgf_zl_tab3.png", str = getlocal("ac_zjzb_lb7"),pos = ccp(448,-10),color = ccc3(255,255,255)},
    }
    for k,v in pairs(tabArr) do
        local tabSp = G_addSp(banner, v.pos, v.sp, {noTouch=true,anchorCcp=ccp(0,1),childNum=2})
        G_addLb(tabSp, ccp(G_getW(tabSp)/2,G_getH(tabSp)/2 + 6), v.str, G_getLS(20,18), {anchorCcp=ccp(0.5,0.5),fColor = v.color})
    end

    self.tvData = acHdsgVoApi:getCfg("battlePass")

    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)

    local tvHeight = G_getPy(banner) - G_getH(banner) - 55
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW, tvHeight-95),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(0,95))
    self.bgLayer:addChild(self.tv, 1)
    
    G_addMaskTouch(self.bgLayer, self.layerNum, tvHeight, 115, {touchNum = 3})

    local function scrollToCurrentDay()
        -- 添加延迟确保tableView完成布局
        G_DelayTime(self.bgLayer, function()
            if self.tv and self.tvData then
                local cellHeight = 108  -- 战令单行高度
                local viewHeight = self.tv:getViewSize().height -- 可视区域高度
                local totalCells = SizeOfTable(self.tvData)
                
                -- 性能优化：判断是否需要定位
                -- 1. 如果关卡数量很少，一屏就能显示完，不需要滚动
                local totalContentHeight = totalCells * cellHeight
                if totalContentHeight <= viewHeight then
                    return -- 内容高度不超过视窗，不需要滚动
                end
                
                local targetIndex = nil
                
                -- 找到第一个可领奖的关卡
                for i = 1, totalCells do
                    local zlState = acHdsgVoApi:getZlState(i)
                    if zlState.basic == 1 or zlState.advanced == 1 or zlState.extra == 1 then
                        targetIndex = i
                        break
                    end
                end
                
                -- 如果没有可领奖的，定位到当前通关关卡位置
                if not targetIndex then
                    local currentLevel = acHdsgVoApi:getZlLevel() or 0
                    -- 如果没有任何进度，不需要定位
                    if currentLevel <= 0 then
                        return
                    end
                    -- 定位到当前通关关卡（让用户看到自己的通关成就）
                    targetIndex = math.min(currentLevel, totalCells)
                end
                
                -- 计算目标位置
                -- tableView索引：第1关对应索引0，第6关对应索引5
                local cellIndex = targetIndex - 1  -- 转换为cell索引（从0开始）
                
                -- 参考acYfqhTab1的定位逻辑：
                -- tvPosY = math.min(G_SH-2700 + self.tvH * showLv, 0)
                -- 根据我们的情况调整：
                local tvPosY = math.min(viewHeight - totalContentHeight + cellHeight * cellIndex, 0)
                local targetY = tvPosY
                
                -- 执行滚动定位
                local recordPoint = ccp(0, targetY)
                self.tv:recoverToRecordPoint(recordPoint)
            end
        end, 0.1)
    end
    scrollToCurrentDay()

    self.bottomBg = G_addSp2(self.bgLayer, ccp(G_SW/2,0), "ac_jdgf_zl_bottom.png", {anchorCcp=ccp(0.5,0), childNum=3})

    self:initBottomView()
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function acHdsgHelpDialog:eventHandler(handler,fn,idx,cel)
    local cellH = 108
    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(self.tvData)
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(G_SW,cellH)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local index = idx + 1
        local function checkTvScroll()
            if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                local zlState = acHdsgVoApi:getZlState(index)
                if zlState.basic == 1 or zlState.advanced == 1 or zlState.extra == 1 then
                    acHdsgVoApi:requestBpReward(function()
                        if self:checkCanRefresh() == true then
                            -- 刷新界面
                            self:refresh()
                        end
                    end)
                    return false
                end
                return true
            else
                return false
            end
        end
       
        local data = self.tvData[idx+1]
        local midY = cellH / 2 + 8
        if data then
            -- 获取该关卡的战令状态
            local zlState = acHdsgVoApi:getZlState(index)
            
            local lineBgSp = G_addSp(cell, ccp(36,midY), "ac_jdgf_zl_line1.png", {anchorCcp=ccp(0.5,1)})
            local line = G_addSp(cell, ccp(36,midY), "ac_jdgf_zl_line2.png", {anchorCcp=ccp(0.5,1)})
            local gk = G_addSp(cell, ccp(36,midY), "ac_jdgf_zl_icon1.png", {anchorCcp=ccp(0.5,0.5)})
            local gkLb = G_addLb(gk, ccp(G_getW(gk)/2,G_getH(gk)/2), index, G_getLS(20,20), {anchorCcp=ccp(0.5,0.5),fColor = ccc3(255,255,255)})
            
            -- 根据通关状态设置关卡图标的颜色
            if zlState.basic == 0 then
                -- 未通关，显示灰色
                -- gk:setColor(ccc3(150, 150, 150))
                -- gkLb:setColor(ccc3(150, 150, 150))
            end
            
            local rbg_1 = zlState.basic  == 1 and "ac_jdgf_zl_cbg1_2.png" or "ac_jdgf_zl_cbg1_1.png"
            local rbg_2 = zlState.advanced  == 1 and "ac_jdgf_zl_cbg2_2.png" or "ac_jdgf_zl_cbg2_1.png"
            local rbg_3 = zlState.extra  == 1 and "ac_jdgf_zl_cbg3_2.png" or "ac_jdgf_zl_cbg3_1.png"

            local rbg1 = G_addSp(cell, ccp(77,cellH), rbg_1, {anchorCcp=ccp(0,1)})
            local rbg2 = G_addSp(cell, ccp(264,cellH), rbg_2, {anchorCcp=ccp(0,1)})
            local rbg3 = G_addSp(cell, ccp(451,cellH), rbg_3, {anchorCcp=ccp(0,1)})

            local rmask1 = G_addSp(rbg1, ccp(0,0), "ac_jdgf_zl_cbg_mask.png", {childNum = 5 ,NoTouch=true,anchorCcp=ccp(0,0)})
            local rmask2 = G_addSp(rbg2, ccp(0,0), "ac_jdgf_zl_cbg_mask.png", {childNum = 5 ,NoTouch=true,anchorCcp=ccp(0,0)})
            local rmask3 = G_addSp(rbg3, ccp(0,0), "ac_jdgf_zl_cbg_mask.png", {childNum = 5 ,NoTouch=true,anchorCcp=ccp(0,0)})

            rmask1:setVisible(zlState.basic == 0)
            rmask2:setVisible(zlState.basic == 0)
            rmask3:setVisible(zlState.basic == 0)

            -- 1. 基础奖励处理
            local rd1 = FormatItem(data.r,true,true)
            for k, v in pairs(rd1) do
                local x = k == 1 and 20 or 100
                local icon = G_addItem(rbg1,self.layerNum ,ccp(x,50),65,v,{callFun = checkTvScroll,isShowNum = true,touchNum = 2,anchorCcp = ccp(0,0.5)})
                
                -- 根据状态设置奖励显示效果
                if zlState.basic == 0 then
                    -- -- 未通关，显示灰色
                    -- icon:setColor(ccc3(100, 100, 100))
                elseif zlState.basic == 2 then
                    -- 已领取，添加绿色勾选标记
                    -- rmask1:setVisible(true)
                    local maskSprite = G_addScale9Sp(icon, getCenterPoint(icon), "BlackBg.png", 
                    CCRect(4, 4, 2, 2), CCSizeMake(icon:getContentSize().width, icon:getContentSize().height), 
                    {anchorCcp=ccp(0.5,0.5), childNum=1, opacity=180 ,})
                    local checkMark = G_addSp(icon, getCenterPoint(icon), "ac_jdgf_zl_get.png", {scale = 2,anchorCcp=ccp(0.5,0.5)})
                elseif zlState.basic == 1 then
                    -- 可领取，添加发光效果或高亮
                    -- 这里可以添加动画效果
                end
            end
            
            -- 2. 进阶奖励处理
            local rd2 = FormatItem(data.r1,true,true)
            for k, v in pairs(rd2) do
                local x = k == 1 and 20 or 100
                local icon = G_addItem(rbg2,self.layerNum,ccp(x,50),65,v,{callFun = checkTvScroll,isShowNum = true,touchNum = 2,anchorCcp = ccp(0,0.5)})
                
                -- 根据状态设置奖励显示效果
                if zlState.advanced == 2 then
                    -- 已领取，添加绿色勾选标记
                    -- rmask2:setVisible(true)
                    local maskSprite = G_addScale9Sp(icon, getCenterPoint(icon), "BlackBg.png", 
                    CCRect(4, 4, 2, 2), CCSizeMake(icon:getContentSize().width, icon:getContentSize().height), 
                    { anchorCcp=ccp(0.5,0.5), childNum=1, opacity=180 ,})
                    local checkMark = G_addSp(icon, getCenterPoint(icon), "ac_jdgf_zl_get.png", {scale = 2,anchorCcp=ccp(0.5,0.5)})
                elseif zlState.advanced == 1 then
                    -- 可领取，正常显示
                elseif zlState.advanced == 0 or zlState.advanced == 3 then
                    -- 未通关或需购买战令，添加锁图标
                    local lockIcon = G_addSp(icon,ccp(G_getW(icon),G_getH(icon)), "ac_jdgf_zl_lock.png", {scale = 2,anchorCcp=ccp(1,1)})
                end
            end
            
            -- 3. 额外奖励处理
            local rd3 = FormatItem(data.r2,true,true)
            for k, v in pairs(rd3) do
                local x = k == 1 and 20 or 100
                local icon = G_addItem(rbg3,self.layerNum ,ccp(x,50),65,v,{callFun = checkTvScroll,isShowNum = true,touchNum = 2,anchorCcp = ccp(0,0.5)})
                
                -- 根据状态设置奖励显示效果
                if zlState.extra == 2 then
                    -- 已领取，添加绿色勾选标记
                    -- rmask3:setVisible(true)
                    local maskSprite = G_addScale9Sp(icon, getCenterPoint(icon), "BlackBg.png", 
                    CCRect(4, 4, 2, 2), CCSizeMake(icon:getContentSize().width, icon:getContentSize().height), 
                    {anchorCcp=ccp(0.5,0.5), childNum=1, opacity=180 ,})
                    local checkMark = G_addSp(icon, getCenterPoint(icon), "ac_jdgf_zl_get.png", {scale = 2,anchorCcp=ccp(0.5,0.5)})
                elseif zlState.extra == 1 then
                    -- 可领取，正常显示
                elseif zlState.extra == 0 or zlState.extra == 3 then
                    -- 未通关或需购买战令，添加锁图标并置灰
                    local lockIcon = G_addSp(icon,ccp(G_getW(icon),G_getH(icon)), "ac_jdgf_zl_lock.png", {scale = 2,anchorCcp=ccp(1,1)})
                    icon:setColor(ccc3(150, 150, 150))
                end
            end
            
            -- 添加奖励背景的点击功能
            -- self:addRewardBgClickHandler(rbg1, rbg2, rbg3, index, zlState)
            line:setVisible(acHdsgVoApi:getZlLevel() >= index)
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
   elseif fn=="ccTouchEnded"  then
       
   end
end

-- 显示钻石购买战令对话框
function acHdsgHelpDialog:showBuyBattlePassDialog(battlePassType)
    local bpCost = acHdsgVoApi:getCfg("bpCost")
    
    -- 检查钻石是否足够
    if playerVoApi:getGems() < bpCost then
        local function jumpGemDlg()
            G_closeAllCommonDialog()
            vipVoApi:showRechargeDialog(self.layerNum+2)
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),jumpGemDlg,getlocal("dialog_title_prompt"),getlocal("alliance_createAllianceNoGem"),nil,self.layerNum+1)
        return
    end
    
    -- 确认购买对话框
    local function onConfirm()
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.hdsg then
                acHdsgVoApi:updateData(sData.data.hdsg) 
                playerVoApi:setGems(playerVoApi:getGems()-bpCost)
                self:refresh()
                G_showTipsDialog(getlocal("ac_ryml_lb18"))
            end
        end
        socketHelper:hdsg_helpBuy(realSwitchSubTab)
    end
    
    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("ac_yfqh_hint",{bpCost}),nil,self.layerNum+1)
end


function acHdsgHelpDialog:initBottomView()
    local btnFunc = function(tag)
        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        
        if tag == 1 then
            -- 一键领取：收集所有可领取的奖励
            self:onKeyReceiveAllRewards()
        elseif tag == 2 then
            -- 进阶战令按钮：钻石购买
            local advancedState = acHdsgVoApi:getZlBtnState(2)
            if advancedState == 0 then
                -- 未购买，显示钻石购买对话框
                self:showBuyBattlePassDialog(1)
            end
            -- 已购买(state=1)时按钮已被隐藏，显示纯文字，不会触发此事件
        elseif tag == 3 then
            -- 额外战令按钮：人民币直购
            local extraState = acHdsgVoApi:getZlBtnState(3)
            if extraState == 0 then
                -- 未购买，执行直购流程
                local rChargeCN = acHdsgVoApi:getCfg("rChargeCN")
                local rChargeGEM = acHdsgVoApi:getCfg("rChargeGEM")
                local parStr=(zgmatchCfg.hdsg  + rChargeCN - 1).."_1"

                if G_curPlatName()=="0" then
                else
                    if G_isZhCN() == false then
                        parStr=(zgmatchCfg.hdsg + rChargeGEM - 1).."_1"
                        G_goZeroPay(rChargeGEM, parStr, self.layerNum)
                    else
                        vipVoApi:gotoRecharge_forZeroPay(rChargeCN, parStr)
                    end
                    G_closeAllCommonDialog()
                end
            end
            -- 已购买(state=1)时按钮已被隐藏，显示纯文字，不会触发此事件
        end
    end
    
    local oy = 22
    
    -- 基础奖励一键领取按钮
    self.basicBtn = G_addBtn(self.bottomBg, self.layerNum, ccp(91,oy), getlocal("ac_lphm_lab4"), 
                             "newUI_btn5.png", "newUI_btn5.png", btnFunc, {touchNum = 4,tag = 1, anchorCcp=ccp(0,0)})
    
    -- 进阶战令按钮（钻石购买）
    local bpCost = acHdsgVoApi:getCfg("bpCost") or 0
    local advBtnItem, _, btnLb = G_addBtn(self.bottomBg, self.layerNum, ccp(279,oy), tostring(bpCost), 
                                "newUI_btn4.png", "newUI_btn4.png", btnFunc, {touchNum = 4,tag = 2, anchorCcp=ccp(0,0)})
    self.advancedBtn = advBtnItem
    
    -- 添加钻石图标到进阶战令按钮
    self.gemIcon = G_addSp(self.advancedBtn, ccp(50, G_getH(self.advancedBtn)/2), "IconGold.png", 
                           {touchNum = 4,anchorCcp=ccp(0.5,0.5), scale=1})

    btnLb:setPositionX(G_getPx(btnLb)+11)
    
    -- 调整按钮文字位置，让钻石图标和数字更好地居中显示
    local advancedBtnLabel = tolua.cast(self.advancedBtn:getChildByTag(101), "CCLabelTTF")
    if advancedBtnLabel then
        advancedBtnLabel:setPosition(ccp(G_getW(self.advancedBtn)/2 + 10, G_getH(self.advancedBtn)/2))
    end
    
    -- 创建进阶战令已解锁文字标签（初始隐藏）
    self.advancedUnlockedLabel = G_addLb(self.bottomBg, ccp(279 + G_getW(self.advancedBtn)/2, oy + G_getH(self.advancedBtn)/2), 
                                        getlocal("backstage30650"), G_getLS(20,18), 
                                        {anchorCcp=ccp(0.5,0.5), fColor=ccc3(255,255,255)})
    self.advancedUnlockedLabel:setVisible(false)
    
    -- 额外战令按钮（人民币直购）
    local rChargeCN = acHdsgVoApi:getCfg("rChargeCN") or 0
    if G_isGermony() == true then
        rChargeCN = acHdsgVoApi:getCfg("rChargeGEM") or 0
    elseif G_isUS() == true then
        rChargeCN = acHdsgVoApi:getCfg("rChargeNA") or 0
    end
    local moneyNum = G_getMoneyName2(rChargeCN)
    self.extraBtn = G_addBtn(self.bottomBg, self.layerNum, ccp(465,oy), moneyNum, 
                             "newUI_btn4.png", "newUI_btn4.png", btnFunc, {tag = 3, anchorCcp=ccp(0,0)})
    
    -- 创建额外战令已解锁文字标签（初始隐藏）
    self.extraUnlockedLabel = G_addLb(self.bottomBg, ccp(465 + G_getW(self.extraBtn)/2, oy + G_getH(self.extraBtn)/2), 
                                     getlocal("backstage30650"), G_getLS(20,18), 
                                     {anchorCcp=ccp(0.5,0.5), fColor=ccc3(255,255,255)})
    self.extraUnlockedLabel:setVisible(false)
    
    -- 初始化按钮状态
    self:updateBottomView()
end

-- 更新底部按钮状态
function acHdsgHelpDialog:updateBottomView()
    if not self.basicBtn or not self.advancedBtn or not self.extraBtn then
        return
    end
    
    -- 【优化】使用统一的按钮状态管理方法
    
    -- 1. 一键领取按钮状态
    local oneKeyState = acHdsgVoApi:getZlBtnState(1)
    self.basicBtn:setEnabled(oneKeyState == 1)
    
    -- 2. 进阶战令按钮状态和文字
    local advancedState = acHdsgVoApi:getZlBtnState(2)
    if advancedState == 1 then
        -- 已购买，隐藏按钮，显示"已解锁"文字
        self.advancedBtn:setVisible(false)
        if self.gemIcon then
            self.gemIcon:setVisible(false)
        end
        if self.advancedUnlockedLabel then
            self.advancedUnlockedLabel:setVisible(true)
        end
    else
        -- 未购买，显示按钮，隐藏"已解锁"文字
        self.advancedBtn:setVisible(true)
        if self.advancedUnlockedLabel then
            self.advancedUnlockedLabel:setVisible(false)
        end
        
        -- 设置按钮文字和图标
        local bpCost = acHdsgVoApi:getCfg("bpCost") or 0
        local advancedBtnLabel = tolua.cast(self.advancedBtn:getChildByTag(101), "CCLabelTTF")
        if advancedBtnLabel then
            advancedBtnLabel:setString(tostring(bpCost))
            -- 显示价格时，文字向右偏移以配合钻石图标
            advancedBtnLabel:setPosition(ccp(G_getW(self.advancedBtn)/2 + 10, G_getH(self.advancedBtn)/2))
        end
        -- 显示钻石图标
        if self.gemIcon then
            self.gemIcon:setVisible(true)
        end
        self.advancedBtn:setEnabled(true)  -- 购买按钮可点击
    end
    
    -- 3. 额外战令按钮状态和文字
    local extraState = acHdsgVoApi:getZlBtnState(3)
    if extraState == 1 then
        -- 已购买，隐藏按钮，显示"已解锁"文字
        self.extraBtn:setVisible(false)
        if self.extraUnlockedLabel then
            self.extraUnlockedLabel:setVisible(true)
        end
    else
        -- 未购买，显示按钮，隐藏"已解锁"文字
        self.extraBtn:setVisible(true)
        if self.extraUnlockedLabel then
            self.extraUnlockedLabel:setVisible(false)
        end
        
        -- 设置按钮文字
        local rChargeCN = acHdsgVoApi:getCfg("rChargeCN") or 0
        local moneyNum = G_getMoneyName2(rChargeCN)
        local extraBtnLabel = tolua.cast(self.extraBtn:getChildByTag(101), "CCLabelTTF")
        if extraBtnLabel then
            extraBtnLabel:setString(moneyNum)
        end
        self.extraBtn:setEnabled(true)  -- 购买按钮可点击
    end
end

-- 一键领取所有可领取的奖励
function acHdsgHelpDialog:onKeyReceiveAllRewards()
    local function rwdCallBack()
        if self:checkCanRefresh() == true then
            -- 刷新界面
            self:refresh()
        end
    end
    acHdsgVoApi:requestBpReward(rwdCallBack)
end

function acHdsgHelpDialog:refresh()
    if self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
    self:updateBottomView()
end


function acHdsgHelpDialog:dispose()
    -- 清理按钮和标签引用
    self.basicBtn = nil
    self.advancedBtn = nil
    self.extraBtn = nil
    self.gemIcon = nil
    self.advancedUnlockedLabel = nil
    self.extraUnlockedLabel = nil
    
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self=nil

    G_rp("public/acJdgf/acJdgfImage")
end




