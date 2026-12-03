-- 活动 军事展览馆 主界面
acJszlgDialog=commonDialog:new()

function acJszlgDialog:new(refreshCallFunc)
    local nc={
    }

    setmetatable(nc,self)
    self.__index=self
    nc.itemUseTb={}
    nc.closeCallFunc = refreshCallFunc
    nc.lastUseNumTb={}

    G_ap("public/acJszlg/acJszlgImages")
    G_ap("public/acJszlg/ac_jszlg_weaponImages1")
    G_ap("public/acJszlg/ac_jszlg_weaponImages2")
    return nc
end

function acJszlgDialog:initTableView()
    local propList = acJszlgVoApi:getAcCfg("acProp")
    self.propInfo = FormatItem(propList, nil, true)

    for k, v in pairs(self.propInfo) do
        self.itemUseTb[v.key] = 0
    end

    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end

    local function refreshFunc()
        self:initContent()
    end
    acJszlgVoApi:requestInitData(refreshFunc)
end

function acJszlgDialog:initContent()
    -- 背景
    local contentBkg = G_addSp_noPlist(self.bgLayer, "public/acJszlg/ac_jszlg_bkg.jpg", ccp(G_SW/2, G_SH-80), {anchorCcp=ccp(0.5, 1), childNum=1, scale=1})
    
    -- 活动时间、i、当前哪个阶段、当前阶段剩余时间、排行奖励展示
    self:addInfoAndTimeLb()

    -- 道具数量展示
    self:refreshItemContent()

    -- 组装按钮
    self.btnY = 55
    local function makeWeaponFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        -- 保存上次使用数量
        self.lastUseNumTb = G_clone(self.itemUseTb)
        self:useAcProp()

    end
    local btnUse = G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW/2, self.btnY), getlocal("ac_jszlg_lb_btnMakeWeapon"), "newUI_btn2.png", "newUI_btn2.png", makeWeaponFunc, {anchorCcp=ccp(0.5, 0.5), childNum=4, touchNum = 2})
    self.btnUse = btnUse

    -- 组装材料选择数量
    self:updateItemUseContent()
end

function acJszlgDialog:useAcProp()
    local function useCallFunc(weaponId, isFirst)
        if G_checkCanRrefreshAfterRequest(self) == true then
            self:updateItemUseContent()
            self:refreshItemContent()
            self:refreshRedShow()
            if weaponId and isFirst ~= nil then
                acJszlgVoApi:showGetWeaponDialog(self.layerNum+1, weaponId, isFirst)
            end
        end
    end
    acJszlgVoApi:useAcProp(useCallFunc, self.itemUseTb)
end

function acJszlgDialog:addInfoAndTimeLb()
    local fontSize = G_getLS(20, 18)
    local sy=G_SH - 110
    -- 活动时间
    local fontSize = G_getLS(20, 18)
    local timeStr1 = acJszlgVoApi:getTimeStr()
    G_addWrapLb(self.bgLayer, ccp(G_SW/2, sy), getlocal("activity_timeLabel"), fontSize, G_SW - 20, {anchorCcp=ccp(0.5, 0), lbType="center", fColor=G_subTitleColor})
    G_addWrapLb(self.bgLayer, ccp(G_SW/2, sy), timeStr1, fontSize, G_SW - 20, {anchorCcp=ccp(0.5, 1), lbType="center"})

    -- i
    local minNum = acJszlgVoApi:getAcCfg("minValues")[1]
    local maxNum = acJszlgVoApi:getAcCfg("maxValues")[1]

    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW - 25, sy), 6, "ac_jszlg_info", {childNum=3, anchorCcp=ccp(1, 0.5), paramTb={{}, {minNum, maxNum}, {}}})

    local redIcon
    local function btnFunc(tag)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if tag == 1 then -- 组装记录
            acJszlgVoApi:showMakeRecordSD(self.layerNum+1)
        elseif tag == 2 then -- 今日委托任务
            local function closeCallBack()
                acJszlgVoApi:setTodayShowFlag()
                self:refreshRedShow()
            end
            acJszlgVoApi:showTaskInfoDialog(self.layerNum+1, closeCallBack)
        elseif tag == 3 then --成就
            local function closeCallFunc()
                self:refreshRedShow()
            end
            acJszlgVoApi:showAchievementSD(self.layerNum+1, closeCallFunc)
        elseif tag == 4 then -- 图鉴
            acJszlgVoApi:showWeaponBookSD(self.layerNum+1)
        end
    end
    -- 组装记录
    local btnRecord = G_addBtn(self.bgLayer, self.layerNum, ccp(65, G_SH-185), " ", "adj_icon_record.png", "adj_icon_record.png", btnFunc, {anchorCcp=ccp(0.5, 0.5), childNum=3, touchNum = 1, tag=1})
    -- 每日任务
    local btnDailyTask = G_addBtn(self.bgLayer, self.layerNum, ccp(215, G_is5x(G_SH-665, G_SH-500)), " ", "ac_jszlg_bubble.png", "ac_jszlg_bubble.png", btnFunc, {anchorCcp=ccp(0, 0), childNum=3, touchNum = 1, tag=2})
    local descStr = getlocal("ac_jszlg_lb_btnTaskDesc")
    local descLb = G_addWrapLb(btnDailyTask, getCenterPoint(btnDailyTask), descStr, 22, G_getW(btnDailyTask)-20, {anchorCcp=ccp(0.5, 0.5), lbType="center", childNum=1})
    redIcon = G_addSp(btnDailyTask, ccp(G_getW(btnDailyTask), G_getH(btnDailyTask)), "newNumBg.png", {anchorCcp=ccp(0.5, 1),childNum=2})

    local todayShowFlag = acJszlgVoApi:getTodayShowFlag()
    local hasDailyReward = acJszlgVoApi:getTodayTaskRewardCanGet()
    redIcon:setVisible(todayShowFlag or hasDailyReward)
    self.redTask = redIcon

    -- 成就任务
    local funcBtnY = G_is5x(G_SH-760, G_SH-600)
    local btnAchievement = G_addBtn(self.bgLayer, self.layerNum, ccp(30, funcBtnY), getlocal("ac_jszlg_lb_btnAchiTask"), "ac_jszlg_btn.png", "ac_jszlg_btn.png", btnFunc, {anchorCcp=ccp(0, 0.5), childNum=3, touchNum = 1, tag=3, ftag=11})
    local btnLb1 = tolua.cast(btnAchievement:getChildByTag(11),"CCLabelTTF")
    if btnLb1 then
        btnLb1:setColor(ccc3(0, 0, 0))
        btnLb1:setPositionY(G_getH(btnAchievement)-69)
    end
    self.redAchievement = G_addSp(btnAchievement, ccp(G_getW(btnAchievement)-20, 65), "newNumBg.png", {anchorCcp=ccp(0, 0.5),childNum=2})
    local showFlag = acJszlgVoApi:checkHasAchievementR()
    self.redAchievement:setVisible(showFlag)
    -- 武器图鉴
    local btnWeaponBook = G_addBtn(self.bgLayer, self.layerNum, ccp(205, funcBtnY), getlocal("ac_jszlg_lb_btnWeaponBook"), "ac_jszlg_btn.png", "ac_jszlg_btn.png", btnFunc, {anchorCcp=ccp(0, 0.5), childNum=3, touchNum = 1, tag=4, ftag=11})
    local btnLb2 = tolua.cast(btnWeaponBook:getChildByTag(11),"CCLabelTTF")
    if btnLb2 then
        btnLb2:setColor(ccc3(0, 0, 0))
        btnLb2:setPositionY(G_getH(btnWeaponBook)-69)
    end
end

function acJszlgDialog:refreshItemContent()
    if self.itemPanel and tolua.cast(self.itemPanel, "LuaCCScale9Sprite") then
        self.itemPanel:removeFromParentAndCleanup(true)
        self.itemPanel = nil
    end

    self.itemPanel = G_addScale9Sp(self.bgLayer, ccp(G_SW-15, G_is5x(G_SH-690, G_SH-530)), "ac_jszlg_itemBg.png", CCRect(194,2,1,1), CCSizeMake(218, 90), {anchorCcp=ccp(1, 1), childNum=2})

    local function getHandler(object, name, tag)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        -- 活动结束了
        local vo=acJszlgVoApi:getAcVo()
        if activityVoApi:isStart(vo)==false then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("acOver"),30)
            do return end
        end

        local waysTb = acJszlgVoApi:getAcCfg("getActive"..tag)
        acJszlgVoApi:showPropGetWaysSD(self.layerNum + 1, getlocal("tactical_getWay"), "jszlg", waysTb)
    end


    local iconSize = 30
    local iconBgY = G_getH(self.itemPanel) - 10
    local nodeW = 140
    for k, v in pairs(self.propInfo) do
        local itemInfo = self.propInfo[k]
        local ownNum = acJszlgVoApi:getAcItemNum(itemInfo.key)

        -- 图标背景
        local iconBg = G_addScale9Sp(self.itemPanel, ccp(G_getW(self.itemPanel)-10, iconBgY), "BlackBg.png", CCRect(2,2,2,2), CCSizeMake(140, 30), {anchorCcp=ccp(1, 1), childNum=1, opacity=100})
        local iconY = G_getH(iconBg)/2
        -- 图标
        local icon,scale=G_getItemIcon(itemInfo, iconSize, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
        icon:setAnchorPoint(ccp(0, 0.5))
        icon:setPosition(ccp(0, iconY))
        icon:setTouchPriority(-(self.layerNum-1)*20-3)
        iconBg:addChild(icon,1)
        
        -- 数量
        local numLb = G_addLb(iconBg, ccp(50, iconY), "x"..FormatNumber(ownNum), 18, {anchorCcp=ccp(0, 0.5), childNum=1})

        -- 获取途径
        local getSp = G_addSp(iconBg, ccp(G_getW(iconBg), iconY), "newUI_plusBtn.png", {anchorCcp=ccp(1, 0.5), tag=k, layerNum=self.layerNum, callFun=getHandler, touchNum=2})
        getSp:setScale(27/G_getW(getSp))
        iconBgY = iconBgY - 40
    end
end

function acJszlgDialog:refreshBtnStatus()
    if self.btnUse then
        local canUse = true -- 是不是能使用材料（PS：某个材料没达到使用下限的话不允许使用道具）
        local itemTypeNum = SizeOfTable(self.propInfo)
        local minValues = acJszlgVoApi:getAcCfg("minValues")
        local maxValues = acJszlgVoApi:getAcCfg("maxValues")

        for i=1, itemTypeNum, 1 do
            local itemKey = self.propInfo[i].key
            local ownNum = acJszlgVoApi:getAcItemNum(itemKey)
            if ownNum < minValues[i] or self.itemUseTb[itemKey] < minValues[i] or self.itemUseTb[itemKey] > maxValues[i] then
                canUse = false
            end
        end
        self.btnUse:setEnabled(canUse)
    end

end

function acJszlgDialog:updateItemUseContent()
    local itemTypeNum = SizeOfTable(self.propInfo)
    local eachLineH = 80
    local bgH = itemTypeNum*eachLineH+20

    -- 可使用道具的配置上的数量限制
    local minValues = acJszlgVoApi:getAcCfg("minValues")
    local maxValues = acJszlgVoApi:getAcCfg("maxValues")

    local ownNumTb = {}
    for i=1, itemTypeNum, 1 do
        local ownNum = acJszlgVoApi:getAcItemNum(self.propInfo[i].key)
        ownNumTb[i] = ownNum
    end

    self:refreshBtnStatus()

    if self.sliderBg and tolua.cast(self.sliderBg, "LuaCCSprite") then
        self.sliderBg:removeFromParentAndCleanup(true)
        self.sliderBg = nil
    end
    
    self.sliderBg=G_addSp_noPlist(self.bgLayer, "public/acJszlg/ac_jszlg_bkg4.png", ccp(G_SW/2, self.btnY*2), {anchorCcp=ccp(0.5, 0), childNum=2, layerNum=self.layerNum, touchNum=1})

    -- 标题
    G_addLb(self.sliderBg, ccp(G_getW(self.sliderBg)/2, G_getH(self.sliderBg)-20), getlocal("ac_jszlg_lb_material"), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=1})

    local itemIconX = 10
    local itemIconSize = 70
    local itemIconY = bgH - 10 - (eachLineH/2)
    for i = 1, itemTypeNum, 1 do
        local  canUseMaxNum = math.min(maxValues[i], ownNumTb[i]) -- 可以使用的道具数量
        local canUseMinNum = math.max(minValues[i], ownNumTb[i]) -- 至少需要使用的道具数量

        local itemInfo = self.propInfo[i]
        local itemKey = itemInfo.key
        -- 道具图标
        local itemIcon, iconScale=G_getItemIcon(itemInfo, itemIconSize, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
        itemIcon:setAnchorPoint(ccp(0, 0.5))
        itemIcon:setPosition(ccp(itemIconX, itemIconY))
        itemIcon:setTouchPriority(-(self.layerNum-1)*20-4)
        self.sliderBg:addChild(itemIcon, 1)

        local lbNum_left = GetTTFLabel(minValues[i].."/", 18)
        lbNum_left:setAnchorPoint(ccp(1,0.5))
        lbNum_left:setPosition(158, itemIconY)

        local lbNum_right = GetTTFLabel(canUseMaxNum,18)
        lbNum_right:setAnchorPoint(ccp(0,0.5))
        lbNum_right:setPosition(lbNum_left:getPositionX(), itemIconY)
        if ownNumTb[i] < minValues[i] then
            lbNum_right:setColor(G_ColorRed)
        end

        self.sliderBg:addChild(lbNum_left, 2)
        self.sliderBg:addChild(lbNum_right, 2)

        -- 滑动条部分
        local function sliderTouch(handler,object)
            local count = math.floor(object:getValue())
            self.itemUseTb[itemKey]=count

            lbNum_left:setString(math.max(minValues[i], count).."/")
            lbNum_right:setString(canUseMaxNum)
            if ownNumTb[i] < minValues[i] then
                lbNum_right:setColor(G_ColorRed)
            end
            self:refreshBtnStatus()
        end

        local spBg =CCSprite:createWithSpriteFrameName("newUI_proBkg2.png")
        local spPr =CCSprite:createWithSpriteFrameName("newUI_pro2.png")
        local spPr1 =CCSprite:createWithSpriteFrameName("newUI_pro3.png")
        local slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch)
        slider:setTouchPriority(-(self.layerNum-1)*20-3)
        slider:setIsSallow(true)
        
        slider:setMinimumValue(minValues[i])
        
        slider:setMaximumValue(canUseMaxNum)
        local useValue = minValues[i]
        if self.lastUseNumTb[itemKey] and ownNumTb[i] >= self.lastUseNumTb[itemKey] then
            useValue = self.lastUseNumTb[itemKey]
        end
        slider:setValue(useValue)
        slider:setPosition(ccp(425, itemIconY))
        self.sliderBg:addChild(slider)

        local function resetSliderValue(valueNum)
            if valueNum and valueNum >= 0 and valueNum <= canUseMaxNum then
                slider:setValue(valueNum)
                self.itemUseTb[itemKey]=valueNum
            end
            self:refreshBtnStatus()
        end

        -- 使用数量的输入
        local function touchNumBg(object,name,tag)
            -- if canUseMaxNum then
            --     local numLen = canUseMaxNum
            --     smallDialog:showSetNumDialog("aD_smallBg.png", CCSizeMake(550,400),CCRect(134, 100, 2, 1),true,self.layerNum+1,numLen,resetSliderValue,getlocal("yh_inputNum_title"),getlocal("tactical_input_title"))
            -- end
        end
        local numBg = LuaCCSprite:createWithSpriteFrameName("newUI_numBkg.png",touchNumBg)
        numBg:setAnchorPoint(ccp(0.5, 0.5))
        numBg:setTouchPriority(-(self.layerNum-1)*20-4)
        numBg:setPosition(158, itemIconY)
        self.sliderBg:addChild(numBg, 1)

        local function addOne()
            if self.itemUseTb[itemKey] and self.itemUseTb[itemKey] < maxValues[i] then
                resetSliderValue(self.itemUseTb[itemKey]+1)
            end
        end
       local function minOne()
            if self.itemUseTb[itemKey] > minValues[i] then
                resetSliderValue(self.itemUseTb[itemKey]-1)
            end
        end
        G_addBtn(slider, self.layerNum, ccp(slider:getContentSize().width+25,slider:getContentSize().height/2), "", "newUI_plusBtn.png", "newUI_plusBtn.png", addOne, {anchorCcp=ccp(0,0.5), touchNum=4})
        G_addBtn(slider, self.layerNum, ccp(-25,slider:getContentSize().height/2), "", "newUI_minBtn.png", "newUI_minBtn.png", minOne, {anchorCcp=ccp(1,0.5), touchNum=4})

        itemIconY = itemIconY - eachLineH
    end

end

-- 刷新相关红点
function acJszlgDialog:refreshRedShow()
    -- 每日任务的红点
    if self.redTask and tolua.cast(self.redTask, "LuaCCSprite") then
        local todayShowFlag = acJszlgVoApi:getTodayShowFlag()
        local hasDailyReward = acJszlgVoApi:getTodayTaskRewardCanGet()
        self.redTask:setVisible(todayShowFlag or hasDailyReward)
    end 

    -- 成就任务奖励红点
    if self.redAchievement and tolua.cast(self.redAchievement, "LuaCCSprite") then
        local showFlag = acJszlgVoApi:checkHasAchievementR()
        self.redAchievement:setVisible(showFlag)
    end
end

function acJszlgDialog:update()
    self:refreshItemContent()
end

function acJszlgDialog:tick()
    local vo=acJszlgVoApi:getAcVo()
    if activityVoApi:isStart(vo)==false then
        self:close()
        do return end
    end
end

function acJszlgDialog:dispose()
    if self.closeCallFunc then
        self.closeCallFunc()
    end

    G_rp("public/acJszlg/acJszlgImages")
    G_rp("public/acJszlg/ac_jszlg_weaponImages1")
    G_rp("public/acJszlg/ac_jszlg_weaponImages2")
    G_rj("public/acJszlg/ac_jszlg_bkg.jpg")
    G_rj("public/acJszlg/ac_jszlg_bkg4.png")
    self.layerNum = nil
    self.propInfo = nil

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil

end