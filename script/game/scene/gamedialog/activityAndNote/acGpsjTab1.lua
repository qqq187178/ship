acGpsjTab1={}

function acGpsjTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self
    self.tabIndex = 1 -- 当前选中的是第几个页签
    self.tabTb={}
    self.redTb={}
    self.lbTb={}

    spriteController:addPlist("public/alienStone/alienStoneImage.plist")
    spriteController:addTexture("public/alienStone/alienStoneImage.pvr.ccz")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/achhjj.plist")
    return nc
end 

function acGpsjTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acGpsjTab1:initTableView()
    local acVo = acGpsjVoApi:getAcVo()
    local curPlatCfg = acGpsjVoApi:getPlatCfg()
    local moneyNum=G_getMoney_ac(curPlatCfg.charge[self.groupIndex] or 1)
    local payCfg=G_getPayCfg("platCfgStoreCfg")
    local mType=payCfg.moneyType[GetMoneyName()]
    local groupsData = acGpsjVoApi:getTotalScoreTabCount() -- 积分分组数据
    local totalGroupCount = #groupsData -- 当前分组数量
    self.groupIndex = groupsData[self.tabIndex]

	local sy = G_SH - 160 - 150
    local fontSize = G_getLS(20, 16)

    -- banner
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	local bkg = G_addSp_noPlist(self.bgLayer, "public/acGpsj/ac_gpsj_bannerBkg.jpg", ccp(G_VisibleSizeWidth*0.5,sy + 5), {anchorCcp=ccp(0.5,1), childNum=1, touchNum=4, layerNum=self.layerNum})
	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    -- 刷新时间
    local refreshLeftTime = acGpsjVoApi:getScoreRefreshTime(self.groupIndex)
    local timeStr = getlocal("ac_gpsj_lb10", {G_getCountdownTimeStr(refreshLeftTime)})
	local timebg=G_addScale9Sp(self.bgLayer, ccp(G_VisibleSizeWidth/2, sy), "acHhjj_kuang3.png", CCRect(15,23,1,1), CCSizeMake(G_getW(bkg) - 20 , 60), {anchorCcp=ccp(0.5,1), childNum=2} )
    self.refreshTimeLb = G_addWrapLb(timebg, ccp(G_getW(timebg)/2, G_getH(timebg)/2), timeStr, fontSize, timebg:getContentSize().width - 130, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
    -- i
    local function touch(tag,object)
        local sd=smallDialog:new()
        local tabStr = {"\n",getlocal("ac_gpsj_tab1_group"..self.groupIndex.."_info5"),"\n",getlocal("ac_gpsj_tab1_group"..self.groupIndex.."_info4"),"\n",getlocal("ac_gpsj_tab1_group"..self.groupIndex.."_info3"),"\n",getlocal("ac_gpsj_tab1_group"..self.groupIndex.."_info2"),"\n",getlocal("ac_gpsj_tab1_group"..self.groupIndex.."_info1"),"\n"}
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil,nil,nil,true)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local menuItemDesc=GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(1, 0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(G_getW(timebg) - 10, G_getH(timebg)/2))
    timebg:addChild(menuDesc,5)

    -- 前往按钮
    local function gotoHandler()
        if self.groupIndex == 1 then -- 每日任务
            G_closeAllCommonDialog()
            taskVoApi:updateDailyTaskNum()
            require "luascript/script/game/scene/gamedialog/taskDialog"
            local td = taskDialog:new()
            local tbArr={getlocal("taskPage"),getlocal("dailyTaskPage")}
            if base.funmerge and base.funmerge==1 and base.checkfunmerge and base.checkfunmerge==true then
                tbArr={getlocal("taskPage"),getlocal("dailyTaskPage"),getlocal("task_tab3_title")}
            end
            local vd = td:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("task"),true,dlayerNum)
            sceneGame:addChild(vd, 3)
            td:tabClick(1)
        end
    end
    local iconGoto = G_addSp(self.bgLayer, ccp(G_SW - 20, timebg:getPositionY() - G_getH(timebg) - 40), "ac_gpsj_gotoBtn.png", {anchorCcp=ccp(1, 0.5), childNum=1})
    local descLb1 = G_addLb(self.bgLayer, ccp(iconGoto:getPositionX() - G_getW(iconGoto) - 10, iconGoto:getPositionY()), getlocal("ac_gpsj_groupName"..self.groupIndex), G_getLS(22,18), {anchorCcp=ccp(1,0.5), fColor=G_ColorYellow, childNum=2})
    local lineSp = G_addScale9Sp(self.bgLayer, ccp(descLb1:getPositionX() + 5, descLb1:getPositionY() - G_getH(descLb1)/2  - 5), "ac_gpsj_line.png", CCRect(2, 2, 1, 1), CCSizeMake(G_getW(descLb1) + 10, 2), {anchorCcp=ccp(1, 0)})
    G_addScale9Sp(self.bgLayer, ccp(iconGoto:getPositionX(), iconGoto:getPositionY()), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_getW(iconGoto) + G_getW(descLb1) + 15, G_getH(iconGoto)), {anchorCcp=ccp(1, 0.5), opacity=0, childNum=2, touchNum=5, layerNum=self.layerNum, callFun=gotoHandler})

    -- 类型选择按钮
    local hasChoosed = acGpsjVoApi:checkHasChoosed(self.groupIndex)
    self.typeIcon = nil -- 当前选中的奖励类型的图标
    -- 类型图标下面的背景
    local function showSelect(a, b, tag)
        local choosed = acGpsjVoApi:checkHasChoosed(self.groupIndex)
        if choosed and acGpsjVoApi:canChangeType(self.groupIndex) == false then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("ac_gpsj_lb2"), 28)
            do return end
        end
        local function callFunc(tag)
            if tag == nil then
                do return end
            end
            self:updateUI(tag)
        end
        acGpsjVoApi:showSelectDialog(self.groupIndex, self.layerNum + 1, callFunc)
    end
    self.typeBg = G_addScale9Sp(bkg, ccp(90, 80), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(100, 100), {anchorCcp=ccp(0.5, 0.5), opacity=0, childNum=2})

    G_addBtn(bkg, self.layerNum, ccp(90, 80), "", "ac_gpsj_btnSelect.png", "ac_gpsj_btnSelect_down.png", showSelect,{anchorCcp=ccp(0.5, 0.5), touchNum=5, childNum=1})
    G_addWrapLb(bkg, ccp(90, 40), getlocal("ac_gpsj_lb4"), G_getLS(20,18), 160, {anchorCcp=ccp(0.5, 1), lbType="center", childNum=3}) -- 选择类型

    if hasChoosed then
        local curType, showType = acGpsjVoApi:getCurAwardTypebyGroup(self.groupIndex) -- 当前组别中选中的是第几个奖励类型
        self.typeIcon = G_addSp(self.typeBg, getCenterPoint(self.typeBg), "ac_gpsj_rewardType_"..showType..".png", {anchorCcp=ccp(0.5, 0.5)})
    end

    -- 解锁按钮
    local groupData = acGpsjVoApi:getCurGroupData(self.groupIndex)
    local hasGotChargeReward = acGpsjVoApi:hasGotChargeRewardByGroupIndex(self.groupIndex)
    local costStr=getlocal("ac_dybjj_lb1",{moneyNum,mType})
    local function clkHandler()
        local groupData = acGpsjVoApi:getCurGroupData(self.groupIndex)
        if groupData.b <= 0 then -- 没充值
            -- 充值弹板
            require "luascript/script/game/scene/gamedialog/activityAndNote/acGpsjChargeDialog"
            local td = acGpsjChargeDialog:new()
            td:init(self.layerNum+1, self.groupIndex)
        else
            local hasGotChargeReward = acGpsjVoApi:hasGotChargeRewardByGroupIndex(self.groupIndex)
            if hasGotChargeReward == false then
                local function requestCallBack(reward)
                    self:updateUI(nil, true)
                    -- 获得铭牌积分的提示
                    local dataCfg = acGpsjVoApi:getScoreCfg(self.groupIndex)
                    local scoreKey = gpsjCfg.groupScore[self.groupIndex].score -- 积分奖励配置
                    local scoreCount = 0
                    for k, v in pairs(scoreKey) do
                        if reward and reward.score and reward.score[k] then
                            scoreCount = reward.score[k]
                        end
                    end
                    if self.groupIndex == 1 then -- 每日任务铭牌积分
                        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("ac_gpsj_lb11", {scoreCount}), 28)
                    end
                end
                acGpsjVoApi:getChargeReward(self.groupIndex, requestCallBack)
            else
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("ac_gpsj_lb9"), 28)
                do return end
            end            
        end
    end
    if groupData.b > 0 then -- 解锁了
        if hasGotChargeReward == false then
            costStr=getlocal("daily_scene_get")
        else
            costStr=getlocal("activity_hadReward")
        end
    end
    self.unlockBtn=G_addBtn(bkg, self.layerNum, ccp(G_getW(bkg) - 110, 10), costStr, "ac_dybjj_btn1.png", "ac_dybjj_btn2.png", clkHandler,{anchorCcp=ccp(0.5, 0), lbTag = 1000, touchNum=5})
    self.unlockBtn:setEnabled(hasGotChargeReward == false)
    
    -- 按钮红点
    self.redSp = G_addSp(self.unlockBtn, ccp(self.unlockBtn:getContentSize().width-2,50), "NumBg.png", {anchorCcp=ccp(0.5, 0.5), scale=0.8})
    
    self.redSp:setVisible(groupData.b > 0 and groupData.b > groupData.g)

    self.btnLb = tolua.cast(self.unlockBtn:getChildByTag(1000),"CCLabelTTF")
    self.btnLb:setColor(ccc3(112,55,55))

    -- 按钮上的描述
    G_addWrapLb(bkg, ccp(G_getW(bkg) - 110, 70), getlocal("ac_gpsj_lb3"), G_getLS(22,18), 200, {anchorCcp=ccp(0.5, 0), lbType="center"})

    -- tab按钮 （小于两个的话这行就不展示了，只展示第一分组的内容）
    local contentPosY = bkg:getPositionY() - G_getH(bkg) - 5

    if totalGroupCount >= 2 then -- todo
        local btnW=(G_SW/totalGroupCount) - 5
        local midW=5
        local sx=G_getCenterSx(G_SW, btnW, totalGroupCount, midW)
        local btnPosY=contentPosY-26

        for i=1,totalGroupCount do
            local opacity1=self.tabIndex==i and 0 or 255
            local opacity2=self.tabIndex==i and 255 or 0
            local function clkTabFun(a,b,tag)
                if tag==self.tabIndex then
                    do return end
                end
                self.tabTb[self.tabIndex][1]:setOpacity(255)
                self.tabTb[self.tabIndex][2]:setOpacity(0)

                self.tabIndex = tag
                self.groupIndex = groupsData[tag]
                
                self.tabTb[self.tabIndex][1]:setOpacity(0)
                self.tabTb[self.tabIndex][2]:setOpacity(255)

                local choosed = acGpsjVoApi:checkHasChoosed(self.groupIndex)
                if choosed then
                    local chooseType, showType = acGpsjVoApi:getCurAwardTypebyGroup(self.groupIndex)
                    self:updateUI(showType, true)
                else
                    if self.typeIcon ~= nil then
                        self.typeIcon:removeFromParentAndCleanup(true)
                        self.typeIcon=nil
                    end
                    self:updateUI(nil, true)
                end
            end

            local btnX=sx + (i-1)*(btnW + midW)

            local picStr1 = "alien_stone_tab.png"
            local picStr2 = "alien_stone_tab_down.png"
    
            local btn1=G_addSp(self.bgLayer, ccp(btnX, btnPosY), picStr1, {layerNum=self.layerNum+1, touchNum=6, callFun=clkTabFun, anchorCcp=ccp(0.5, 0.5), tag=i, opacity=opacity1})
            local btn2=G_addSp(self.bgLayer, ccp(btnX, btnPosY), picStr2, {layerNum=self.layerNum+1, touchNum=6, callFun=clkTabFun, anchorCcp=ccp(0.5, 0.5), tag=i, opacity=opacity2})
            btn1:setScaleX(btnW/G_getW(btn1))
            btn2:setScaleX(btnW/G_getW(btn2))
            table.insert(self.tabTb, {btn1, btn2})

            local tabBtnLb=G_addWrapLb(self.bgLayer, ccp(btnX, btnPosY), getlocal("ac_gpsj_groupName"..i), G_getLS(18,16), btnW-4, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
            table.insert(self.lbTb, tabBtnLb)

            local redSp=G_addSp(self.bgLayer, ccp(btnX+btnW*0.5+5, btnPosY+(G_getH(btn1)*0.5)-10), "IconTip.png", {anchorCcp=ccp(1, 0.5)})
            table.insert(self.redTb, redSp)
            
            contentPosY = btnPosY - G_getH(btn1)/2 - 5
        end
        self:refreshRed()
    else -- 只有一组的情况
    end

    -- title
    local titleBg = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, contentPosY), "ac_gpsj_titleBg.png", CCRect(116, 18, 1, 1), CCSizeMake(G_SW - 10, 36), {anchorCcp=ccp(0.5, 1), childNum=2}) -- 背景
    
    local totalScore = acGpsjVoApi:getTotalScore(self.groupIndex) -- 总积分值
    local fontColor = ccc3(218,191,114)
    self.scoreLb = G_addLb(titleBg, ccp(10, G_getH(titleBg)/2), totalScore, fontSize, {anchorCcp=ccp(0,0.5), fColor=fontColor})

    -- 基础奖励
    G_addLb(titleBg, ccp(70, G_getH(titleBg)/2), getlocal("alienWeapon_explore_boss_detail_reward"), fontSize, {anchorCcp=ccp(0,0.5), fColor=fontColor})

    -- 额外奖励
    G_addLb(titleBg, ccp(G_getW(titleBg) - 210, G_getH(titleBg)/2), getlocal("ac_zjzb_lb7"), fontSize, {anchorCcp=ccp(0.5,0.5), fColor=fontColor})

    -- 一行描述
    self.botDescLb = G_addWrapLb(self.bgLayer, ccp(G_SW/2, 5), getlocal("ac_gpsj_lb6",{getlocal("ac_gpsj_scoreName"..self.groupIndex)}), G_getLS(22,18), G_SW - 10, {anchorCcp=ccp(0.5, 0), lbType="center"})
    
    -- tv
    local tvPosY = G_getH(self.botDescLb) + 10
    self.tvH=titleBg:getPositionY() - G_getH(titleBg) - 5 - tvPosY

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_SW, self.tvH), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(ccp(0, tvPosY))
    self.tv:setMaxDisToBottomOrTop(10)
    self.bgLayer:addChild(self.tv, 1)

    -- self.originPosY = self.tv:getRecordPoint().y
end

function acGpsjTab1:getScoreRewardNum()
    local dataCfg = acGpsjVoApi:getScoreCfg(self.groupIndex)
    local scoreList = dataCfg.scoreList[self.groupIndex]
    return #scoreList
end

function acGpsjTab1:eventHandler(handler,fn,idx,cel)
    local awardHeight = 130
    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        local cellHeight = awardHeight * self:getScoreRewardNum() + 10
        return CCSizeMake(G_VisibleSizeWidth,cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellHeight = awardHeight * self:getScoreRewardNum() + 10
        local hasChoosed = acGpsjVoApi:checkHasChoosed(self.groupIndex)
        local chooseType = acGpsjVoApi:getCurAwardTypebyGroup(self.groupIndex) or 1
        local dataCfg = acGpsjVoApi:getScoreCfg(self.groupIndex)
        local scoreList = dataCfg.scoreList[self.groupIndex]
        local itemW = 100
    
        for i = 1, #scoreList do
            local bgPosY = cellHeight - 5 - (i - 1) * awardHeight
            
            local freeRewardLen = #FormatItem(scoreList[i].freeReward[1]) -- 基础奖励个数
            local chargeRewardLen = #FormatItem(scoreList[i].chargeReward[1]) -- 额外奖励个数
            local freeItemBeginX = 20
            local chargeItemBeginX = 210
            local awardState = acGpsjVoApi:getAwardState(self.groupIndex, i) -- 奖励领取状态
            
            -- 奖励背景
            local awardBg = G_addSp(cell, ccp(G_SW - 10, bgPosY), "ac_gpsj_itemBg.png", {anchorCcp=ccp(1, 1), childNum = 3})
            local itemPosY = G_getH(awardBg)/2
    
    
            if hasChoosed == false then
                local function showTip()
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("ac_gpsj_lb12"), 28)
                end
                for j1 = 1, freeRewardLen do -- 基础奖励
                    G_addSp(awardBg, ccp(freeItemBeginX + (j1 - 1) * (itemW + 20),itemPosY), "ac_gpsj_tempIcon.png", {anchorCcp=ccp(0, 0.5), childNum = 1, layerNum = self.layerNum, callFun = showTip, touchNum = 2})
                end
                for j2 = 1, chargeRewardLen do -- 额外奖励
                    G_addSp(awardBg, ccp(chargeItemBeginX + (j2 - 1) * (itemW + 20), itemPosY), "ac_gpsj_tempIcon.png", {anchorCcp=ccp(0, 0.5), childNum = 1, layerNum = self.layerNum, callFun = showTip, touchNum = 2})
                end
            else
                local freeReward = FormatItem(scoreList[i].freeReward[chooseType], true) -- 基础奖励
                local chargeReward = FormatItem(scoreList[i].chargeReward[chooseType], true) -- 额外奖励
    
                local awardCanTouch = false
                if awardState == 1 or awardState == 2 then
                    awardCanTouch = true
                end
    
                local function requestCallBack()
                    if self and self.tv then
                        local recordPoint=self.tv:getRecordPoint()
                        self.tv:reloadData()
                        self.tv:recoverToRecordPoint(recordPoint)
                    end
                    self:updateUI()
                end
                local function clickItemIcon(parm)
                    if self.tv and self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                        PlayEffect(audioCfg.mouseClick)
                        local itemIndex = parm[1]
                        if awardState == 0 and itemIndex then
                            acGpsjVoApi:getReward(self.groupIndex, itemIndex, requestCallBack)
                        end
                        return true
                    else
                        return false
                    end
                end
    
                for k1, v1 in pairs(freeReward) do -- 基础奖励
                    local icon,iconScale
                    icon,iconScale=G_getItemIcon(v1,itemW,awardCanTouch,self.layerNum,clickItemIcon,nil,nil,nil,{i})
                    icon:setTouchPriority(-(self.layerNum-1)*20-2)
                    icon:setAnchorPoint(ccp(0, 0.5))
                    icon:setPosition(freeItemBeginX + (k1 - 1) * (itemW + 20), itemPosY)
                    if v1.type=="p" and awardCanTouch then
                        G_showPropDetail2(v1.key,icon,nil,nil,self.layerNum,nil,0)
                    end
    
                    awardBg:addChild(icon, 1)
                    
                    local numLb=GetTTFLabel("x"..FormatNumber(v1.num),25/iconScale)
                    numLb:setAnchorPoint(ccp(1,0))
                    numLb:setPosition(icon:getContentSize().width-5,5)
                    icon:addChild(numLb, 1)
                    -- 奖励显示状态处理 已领取 可领取 普通状态
                    local commonRewardState = acGpsjVoApi:getCommonAwardState(self.groupIndex, i)
                    if commonRewardState == 1 then
                        local maskSp = G_addScale9Sp(icon, getCenterPoint(icon), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(itemW/iconScale, itemW/iconScale), {anchorCcp=ccp(0.5, 0.5), childNum = 2})
                        G_addLb(maskSp, ccp(G_getW(maskSp)/2, G_getH(maskSp)/2), getlocal("activity_hadReward"), G_getLS(18,14), {anchorCcp=ccp(0.5, 0.5), fColor=G_ColorGreenNew})
                    end
                    if commonRewardState == 0 then
                        G_addRectFlicker(icon, 1.4, 1.4)
                    else
                        G_removeFlicker(icon)
                    end
                end
                for k2, v2 in pairs(chargeReward) do -- 额外奖励
                    local icon,iconScale
                    icon,iconScale=G_getItemIcon(v2,itemW,awardCanTouch,self.layerNum,clickItemIcon,nil,nil,nil,{i})
                    icon:setTouchPriority(-(self.layerNum-1)*20-2)
                    icon:setAnchorPoint(ccp(0, 0.5))
                    icon:setPosition(chargeItemBeginX + (k2 - 1) * (itemW + 20), itemPosY)
                    if v2.type=="p" and awardCanTouch then
                        G_showPropDetail2(v2.key,icon,nil,nil,self.layerNum,nil,0)
                    end
    
                    awardBg:addChild(icon, 1)
                    
                    local numLb=GetTTFLabel("x"..FormatNumber(v2.num),25)
                    numLb:setAnchorPoint(ccp(1,0))
                    numLb:setPosition(icon:getContentSize().width-5,5)
                    icon:addChild(numLb, 1)
                    -- 奖励显示状态处理 已领取 可领取 普通状态
                    local chargeRewardState = acGpsjVoApi:getChargeAwardState(self.groupIndex, i)
                    if chargeRewardState == 1 then
                        local maskSp = G_addScale9Sp(icon, getCenterPoint(icon), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(itemW/iconScale, itemW/iconScale), {anchorCcp=ccp(0.5, 0.5), childNum = 2})
                        G_addLb(maskSp, ccp(G_getW(maskSp)/2, G_getH(maskSp)/2), getlocal("activity_hadReward"), G_getLS(18,14), {anchorCcp=ccp(0.5, 0.5), fColor=G_ColorGreenNew})
                    end
                    if chargeRewardState == 0 then
                        G_addRectFlicker(icon, 1.4, 1.4)
                    else
                        G_removeFlicker(icon)
                    end
                end
            end
            
            local awardStateBgStr = "ac_gpsj_hasNotGet.png"
            local fontColor = ccc3(119, 169, 211)
            if awardState == 0 then -- 可领取
                awardStateBgStr = "ac_gpsj_canGet.png"
                fontColor = ccc3(153, 124, 67)
            elseif awardState == 1 then -- 已领取
                awardStateBgStr = "ac_gpsj_hasGot.png"
                fontColor = G_ColorWhite
            end
    
            local needScore = scoreList[i].needScore
            local circle = G_addSp(awardBg, ccp(-15, G_getH(awardBg)/2), awardStateBgStr, {anchorCcp=ccp(0.5, 0.5)})
            G_addLb(circle, getCenterPoint(circle), needScore, G_getLS(18,14), {anchorCcp=ccp(0.5, 0.5), fColor=fontColor})
        end
    
        -- 进度条
        local per = acGpsjVoApi:getPerbyGroup(self.groupIndex)
        local barWidth = cellHeight - 10				
        AddProgramTimer(cell,ccp(30, barWidth/2 + 5 + 45),111,12,nil,"ac_gpsj_proBg.png","ac_gpsj_pro.png",131,1,1)
        local timerSpriteLv = cell:getChildByTag(111)
        timerSpriteLv=tolua.cast(timerSpriteLv,"CCProgressTimer")
        timerSpriteLv:setPercentage(per)
        timerSpriteLv:setRotation(90)
        timerSpriteLv:setScaleX(barWidth/timerSpriteLv:getContentSize().width)
        local bg = cell:getChildByTag(131)
        bg:setRotation(-90)
        bg:setScaleX(barWidth/bg:getContentSize().width)
    
        -- 遮罩
        -- local clipperSize = CCSizeMake(G_SW, 120)
        -- local clipper=CCClippingNode:create()
        -- clipper:setContentSize(clipperSize)
        -- clipper:setAnchorPoint(ccp(0.5, 0))
        -- clipper:setPosition(ccp(G_SW/2, cellHeight - 5))
        -- local stencil=CCDrawNode:getAPolygon(clipperSize, 1, 1)
        -- clipper:setStencil(stencil)
        -- clipper:setTag(101)
        -- cell:addChild(clipper, 4)
    
        -- G_addScale9Sp(clipper, ccp(clipperSize.width/2, clipperSize.height), "BlackBg.png", CCRect(2,2,2,2), clipperSize, {anchorCcp=ccp(0.5, 1), childNum=3})
    

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end

function acGpsjTab1:reachToRecordPoint()
    if self.tv ~= nil then
        local awardHeight = 130
        local per = acGpsjVoApi:getPerbyGroup(self.groupIndex) -- 进度
        local cellHeight = awardHeight * self:getScoreRewardNum() + 10 -- 总高度

        local recordPoint = self.tv:getRecordPoint()
        -- recordPoint.y = - cellHeight * (1 - (per/100))
        recordPoint.y = - cellHeight * (1 - (per/100)) + (self.tvH - awardHeight)
        local leftPer = self.tvH/(cellHeight - 10)
        if per >= (1 - leftPer) * 100 then
            recordPoint.y = - cellHeight * (1 - (per/100))
        end
        self.tv:recoverToRecordPoint(recordPoint)

    end
end

function acGpsjTab1:refreshRed()
    local dataCfg = acGpsjVoApi:getScoreCfg(self.groupIndex)
    local totalGroupCount = #dataCfg.rewardShowList -- 当前分组数量
    for i=1,totalGroupCount do
        if self.redTb[i] then
            if acGpsjVoApi:canRewardByGroupIndex(i)==true then
                self.redTb[i]:setOpacity(255)
            else
                self.redTb[i]:setOpacity(0)
            end
        end
    end
end

function acGpsjTab1:tick()
    local leftTime = acGpsjVoApi:getScoreRefreshTime(self.groupIndex)
    if leftTime <= 0 then
        self:refreshData()
    end
    if self.refreshTimeLb then
        local timeStr = getlocal("ac_gpsj_lb10", {G_getCountdownTimeStr(leftTime)})
        self.refreshTimeLb:setString(timeStr)
    end
end

function acGpsjTab1:refreshData()
    if self.canRefresh == true then
        local function requestCallback()
            self:updateUI()
            self.canRefresh=false
        end
        acGpsjVoApi:requestInitData(requestCallback)
    end
end

function acGpsjTab1:updateUI(rewardType, jumpToRecord)
    -- 选中的奖励类型
    if rewardType ~= nil then
        if self.typeIcon ~= nil then
            self.typeIcon:removeFromParentAndCleanup(true)
            self.typeIcon=nil
        end
        local curType, showType = acGpsjVoApi:getCurAwardTypebyGroup(self.groupIndex) -- 当前组别中选中的是第几个奖励类型
        if self.typeBg then
            self.typeIcon = G_addSp(self.typeBg, getCenterPoint(self.typeBg), "ac_gpsj_rewardType_"..showType..".png", {anchorCcp=ccp(0.5, 0.5)})
        end
    end

    -- 解锁按钮
    local groupData = acGpsjVoApi:getCurGroupData(self.groupIndex)
    local unlockState = acGpsjVoApi:checkUnlock(self.groupIndex) -- 充值了没
    local hasGotChargeReward = acGpsjVoApi:hasGotChargeRewardByGroupIndex(self.groupIndex) -- 充值奖励领了没

    local curPlatCfg = acGpsjVoApi:getPlatCfg()
    local moneyNum=G_getMoney_ac(curPlatCfg.charge[self.groupIndex] or 1)
    local payCfg=G_getPayCfg("platCfgStoreCfg")
    local mType=payCfg.moneyType[GetMoneyName()]
    local costStr = getlocal("ac_dybjj_lb1",{moneyNum,mType})
    if groupData.b and  groupData.b > 0 then -- 充值过
        if hasGotChargeReward == false then
            costStr=getlocal("daily_scene_get")
        else
            costStr=getlocal("activity_hadReward")
        end
    end
    if self.unlockBtn then
        self.unlockBtn:setEnabled(hasGotChargeReward == false)
    end
    if self.btnLb then
        self.btnLb:setString(costStr)
    end

    if self.redSp then
        self.redSp:setVisible(groupData.b > 0 and groupData.b > groupData.g)
    end

    -- 红点
    self:refreshRed()

    -- tv
    if self ~= nil and self.tv ~= nil then
        if jumpToRecord == true then
            self.tv:reloadData()
            self:reachToRecordPoint()
        else
            local recordPoint=self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end
    end

    -- 底下的描述
    self.botDescLb:setString(getlocal("ac_gpsj_lb6",{getlocal("ac_gpsj_scoreName"..self.groupIndex)}))

    -- 对应类型的当前总积分值
    local scoreTotal = acGpsjVoApi:getTotalScore(self.groupIndex)
    self.scoreLb:setString(scoreTotal)

end

function acGpsjTab1:dispose()
    spriteController:removePlist("public/alienStone/alienStoneImage.plist")
    spriteController:removeTexture("public/alienStone/alienStoneImage.pvr.ccz")
    self.typeBg = nil
    self.unlockBtn = nil
    self.btnLb = nil
    self.typeIcon = nil
    self.groupIndex = nil
    self.tabIndex = nil
    self.tv = nil
    self.tabTb = nil
    self.redTb = nil
    self.lbTb = nil
    self.layerNum = nil
    self.tvH=nil
    self.redSp = nil
    self.canRefresh = nil
    -- self.originPosY = nil
    -- self.tvLen=nil
    -- self.cellHeight=nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
