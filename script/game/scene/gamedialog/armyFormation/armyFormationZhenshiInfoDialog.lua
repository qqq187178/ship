-- 阵势信息展示面板
armyFormationZhenshiInfoDialog=commonDialog:new()

function armyFormationZhenshiInfoDialog:new(layerNum, callBackFunc)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    nc.layerNum=layerNum
    nc.callBackFunc=callBackFunc -- 刷新回调

    return nc
end

function armyFormationZhenshiInfoDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    if self.bgLayer then
        self.bgLayer:setOpacity(0)
    end

    -- 背景
    local bkg = G_addSp_noPlist(self.bgLayer, "public/armyFormation/armyFormation_bkg2.jpg", ccp(G_SW*0.5, G_SH), {anchorCcp=ccp(0.5, 1), childNum=1})
    bkg:setScaleY(G_SH/G_getH(bkg))

    -- 关闭按钮
    if self.closeBtn then
        self.closeBtn:removeFromParentAndCleanup(true)
        self.closeBtn = nil
    end
    local btnPic1, btnPic2 = G_getCloseBtnPicName("closeBtn.png","closeBtn_Down.png")
    local function close()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if self.callBackFunc then
            self.callBackFunc()
        end
        return self:close()
    end
    self.closeBtnItem, self.closeBtn = G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW, G_SH), "", btnPic1, btnPic2, close, {anchorCcp=ccp(1, 1), childNum=2, touchNum=4})
    -- 标题
    local titleBg = G_addSp(self.bgLayer, ccp(G_SW/2, G_SH-128), "armyFormation_nameBg.png", {anchorCcp=ccp(0.5, 1), childNum=2})
    G_addWrapLb(titleBg, ccp(G_getW(titleBg)/2, 60), getlocal("armyFormation_lb_strengthFormation"), G_getLS(24, 18), G_getW(titleBg) - 20, {anchorCcp=ccp(0.5,0.5), childNum=1, fColor=G_subTitleColor, lbType="center"})

    G_addSp_noPlist(self.bgLayer, "public/armyFormation/armyFormation_bkg3.png", ccp(G_SW*0.5, titleBg:getPositionY() - G_getH(titleBg) + 40 + 220 - 85), {anchorCcp=ccp(0.5, 1), childNum=1})
    self.formationBg = G_addScale9Sp(self.bgLayer, ccp(G_SW*0.5, titleBg:getPositionY() - G_getH(titleBg) + 10), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, 566), {anchorCcp=ccp(0.5, 1), opacity=0, childNum=2})
    -- 主体内容
    self:refreshMainContent()

    -- 按钮 技能库
    local function getAttrList()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        
        armyFormationVoApi:showAttListDialog(self.layerNum+1)
    end
    local attPreviewIcon = G_addSp(self.bgLayer, ccp(G_SW, 45), "armyFormation_icon_skillStore.png", {anchorCcp=ccp(1, 0), childNum=2, touchNum=2, callFun=getAttrList, layerNum=self.layerNum})
    G_addLb(attPreviewIcon, ccp(G_getW(attPreviewIcon)/2, 20), getlocal("armyFormation_lb_attPool"), G_getLS(20, 18), {anchorCcp=ccp(0.5, 1), childNum=1})
end

function armyFormationZhenshiInfoDialog:refreshMainContent()
    self:refreshZhenshiContent()
    self:refreshBtns()
end

-- 阵势整体信息展示
function armyFormationZhenshiInfoDialog:refreshZhenshiContent()
    if self.contentBg and tolua.cast(self.contentBg, "LuaCCScale9Sprite") then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end
    self.contentBg = G_addScale9Sp(self.formationBg, ccp(0, 0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_getW(self.formationBg), G_getH(self.formationBg)), {anchorCcp=ccp(0, 0), opacity=0})
    -- 阵势图标
    local zhenshiIcon = armyFormationVoApi:getZhenshiIcon(self.layerNum, 2, function()end, self.contentBg, ccp(132, 303), {isAddEff=true})
    -- 属性展示
    self:addAttInfo()
end

-- 阵势属性信息
function armyFormationZhenshiInfoDialog:addAttInfo()
    local formationCfg = armyFormationVoApi:getZhenshiCfg()
    local beginX = 305
    local beginY = G_getH(self.contentBg) - 80
    local lbBeginX = 35
    local pointX = 15
    local allZhenshiInfo = armyFormationVoApi:getZhenshiInfo()
    self.newAttTb, self.newAttCount = armyFormationVoApi:getNewZhenshiInfo() -- 新属性
    -- 所有旗帜中最小的等级
    local minLv = armyFormationVoApi:getFlagMinLv()

    for k, v in pairs(formationCfg) do
        -- 底图
        local attBg = G_addSp(self.contentBg, ccp(beginX, beginY), "armyFormation_contentBg.png", {anchorCcp=ccp(0, 1), childNum=2})
        local needLv = v.needLv
        local zhenshiInfo = allZhenshiInfo[k]
        local isUnlock = (zhenshiInfo[2] == 1)
        local attH = 135
        if isUnlock == true then -- 解锁的
            attH = 175
            local lockStatus = zhenshiInfo[3] -- 当前属性的上锁状态  0 没锁住 1 已经上锁了
            local formationId = zhenshiInfo[1]
            local titleBgStr = lockStatus == 1 and "armyFormation_nameBg1.png" or "armyFormation_nameBg2.png"
            local lockIconStr = lockStatus == 1 and "armyFormation_icon_lock.png" or "armyFormation_icon_unlock.png"
            -- 阵势title
            local titleBg = G_addSp(attBg, ccp(0, G_getH(attBg)), titleBgStr, {anchorCcp=ccp(0, 0), childNum=1})
            local titleLb = G_addLb(titleBg, ccp(20, G_getH(titleBg)/2), getlocal("armyFormation_lb_formationName_"..k), G_getLS(20, 16), {anchorCcp=ccp(0,0.5), childNum=2})
            -- 上锁的按钮
            local function lockAtt(tag, object)
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)

                -- 有没保存的属性，不能上锁 todo
                if self.newAttCount and self.newAttCount > 0 then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("armyFormation_lb_unlockTips1"),28)
                    do return end
                end

                self:lockAttHandler(tag, lockStatus)
            end
            local btnLock = G_addBtn(titleBg, self.layerNum, ccp(110, G_getH(titleBg)/2), "", lockIconStr, lockIconStr, lockAtt, {anchorCcp=ccp(0, 0.5), childNum=1, touchNum=4, tag=k})
            -- 当前的阵势属性文本
            local attDescStr
            if formationId ~= "" then
                attDescStr = armyFormationVoApi:getFormationAttDescById(formationId)
            else
                attDescStr = getlocal("armyFormation_lb_noFormationAtt")
            end
            -- local curAttLb = G_addWrapLb(attBg, ccp(lbBeginX, G_getH(attBg)/2), attDescStr, G_getLS(20, 18), {anchorCcp=ccp(0,0.5), childNum=1, fColor=G_subTitleColor})
            local curAttLb = G_addWrapLb(attBg, ccp(lbBeginX, G_getH(attBg)/2), attDescStr, G_getLS(20, 16), G_getW(attBg) - lbBeginX - 10, {anchorCcp=ccp(0,0.5), childNum=1, fColor=G_subTitleColor})

            -- 白点
            local whitePoint1 = G_addSp(attBg, ccp(pointX, curAttLb:getPositionY()), "armyFormation_decorationFrame.png", {anchorCcp=ccp(0.5, 0.5), childNum=1})
            if self.newAttTb[k] ~= nil and self.newAttTb[k] ~= "" and self.newAttTb[k] ~= 0 then -- 有新属性
                -- 当前使用的随机出来的属性
                curAttLb:setPositionY(G_getH(attBg)/2 + G_getLS(15, 20))
                whitePoint1:setPositionY(curAttLb:getPositionY())
                -- 新属性
                local newAttCfg = armyFormationVoApi:getFormationCfg(self.newAttTb[k])
                local newAttBg = G_addSp(attBg, ccp(50, 0), "armyFormation_attributeBg_"..newAttCfg.quality..".png", {anchorCcp=ccp(0, 0), childNum=1, opacity=0})
                local newIcon = G_addSp(newAttBg, ccp(-10, G_getH(newAttBg)/2), "armyFormation_icon_new.png", {anchorCcp=ccp(0, 0.5), childNum=3,scale=1})
                -- new图标上的光效
                local effSp = G_addOneEff(newIcon, getCenterPoint(newIcon), 10, "armyForamtion_newEff_", {delay = 0.1, isOne=true})
                G_setBlendFunc(effSp, GL_SRC_ALPHA, GL_ONE)
                
                newIcon:setVisible(false)
                local newAttStr = armyFormationVoApi:getFormationAttDescById(self.newAttTb[k])
                -- local newAttLb = G_addLb(newAttBg, ccp(45, G_getH(newAttBg)/2), newAttStr, G_getLS(20, 18), {anchorCcp=ccp(0,0.5), childNum=1})
                local newAttLb = G_addWrapLb(newAttBg, ccp(45, G_getH(newAttBg)/2), newAttStr, G_getLS(20, 16), G_getW(newAttBg) - 45 - 10, {anchorCcp=ccp(0,0.5), childNum=1})
                newAttLb:setVisible(false)
                -- 新属性动画展示
                local function moveCallBack()
                    -- 新属性文字
                    newAttLb:setVisible(true)

                    -- new图标
                    newIcon:setVisible(true)
                    local scaleTo1=CCScaleTo:create(0.3, 1.1)
                    local scaleTo2=CCScaleTo:create(0.3, 1)
                    local delay=CCDelayTime:create(0.2)
                    local scaleTo3=CCScaleTo:create(0.3, 1.1)
                    local scaleTo4=CCScaleTo:create(0.3, 1)
                    local seq_iconNew = G_getActionSequence({scaleTo1, scaleTo2, delay, scaleTo3, scaleTo4})
                    newIcon:runAction(seq_iconNew)
                    local effSp1 = G_addOneEff(newAttBg, getCenterPoint(newAttBg), 10, "armyForamtion_sxtEff_", {delay = 0.1, isOne=true, childNum=2})
                    G_setBlendFunc(effSp1, GL_SRC_ALPHA, GL_ONE)
                end
                local move=CCMoveTo:create(0.4, ccp(0, 0))
                local fadeIn=CCFadeIn:create(0.4)
                local spawn=CCSpawn:createWithTwoActions(move,fadeIn)
                local callFunc=CCCallFuncN:create(moveCallBack)
                local seq = G_getActionSequence({spawn,callFunc})
                newAttBg:runAction(seq)
            end


        else -- 没解锁的
            -- 解锁条件
            -- local conditionLb = G_addLb(attBg, ccp(lbBeginX, G_getH(attBg)/2 + 15), getlocal("armyFormation_lb_unlockNeed", {needLv}), G_getLS(20, 18), {anchorCcp=ccp(0,0.5), childNum=1, fColor=G_subTitleColor})
            local conditionLb = G_addWrapLb(attBg, ccp(lbBeginX, G_getH(attBg)/2 + G_getLS(15, 20)), getlocal("armyFormation_lb_unlockNeed", {needLv}), G_getLS(20, 16), G_getW(attBg) - lbBeginX - 10, {anchorCcp=ccp(0,0.5), childNum=1, fColor=G_subTitleColor})
            local whitePoint1 = G_addSp(attBg, ccp(pointX, conditionLb:getPositionY()), "armyFormation_decorationFrame.png", {anchorCcp=ccp(0.5, 0.5), childNum=1})
            -- 解锁进度
            -- local scheduleLb = G_addLb(attBg, ccp(lbBeginX, G_getH(attBg)/2 - 15), getlocal("armyFormation_lb_unlockSchedule", {minLv, needLv}), G_getLS(20, 18), {anchorCcp=ccp(0,0.5), childNum=1, fColor=G_subTitleColor})
            local scheduleLb = G_addWrapLb(attBg, ccp(lbBeginX, G_getH(attBg)/2 - G_getLS(15, 20)), getlocal("armyFormation_lb_unlockSchedule", {minLv, needLv}), G_getLS(20, 16), G_getW(attBg) - lbBeginX - 10, {anchorCcp=ccp(0,0.5), childNum=1, fColor=G_subTitleColor})
            local whitePoint2 = G_addSp(attBg, ccp(pointX, scheduleLb:getPositionY()), "armyFormation_decorationFrame.png", {anchorCcp=ccp(0.5, 0.5), childNum=1})
        end
        beginY = beginY - attH
    end

end

-- 按钮
function armyFormationZhenshiInfoDialog:refreshBtns()
    if self.btnBg and tolua.cast(self.btnBg, "LuaCCScale9Sprite") then
        self.btnBg:removeFromParentAndCleanup(true)
        self.btnBg = nil
    end
    self.btnBg = G_addScale9Sp(self.bgLayer, ccp(0, 0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, 220), {anchorCcp=ccp(0, 0), opacity=0, childNum=1, layerNum=self.layerNum, touchNum=1})
    local lockAtttrbuteCount = armyFormationVoApi:getLockAtttrbuteCount()
    local unlockFormationCount = armyFormationVoApi:getZhenshiUnlockCount()
    local btnY = 95
    -- 消耗信息展示
    local costNodeY = 170
    -- 锁定消耗
    local lockCostNode = CCNode:create()
    lockCostNode:setAnchorPoint(ccp(0.5,0.5))
    self.btnBg:addChild(lockCostNode)

    local nodeW = 0
    local lockCostLb = G_addLb(lockCostNode, ccp(10, 25), getlocal("armyFormation_lb_lockCost"), G_getLS(20, 18), {anchorCcp=ccp(0,0.5), childNum=1})
    -- 道具图标
    local lockNeedItemCountCfg = armyFormationVoApi:getConfig("lockNeed")
    local lockItemCfg = armyFormationVoApi:getConfig("lockProp")
    local lockItemData = FormatItem(lockItemCfg)[1]
    local leftNeedLockAttCount = unlockFormationCount - lockAtttrbuteCount
    local needNum = 0 -- 锁定属性需要消耗的道具数量
    if lockAtttrbuteCount == 1 then -- 已经锁了一条
        needNum = lockNeedItemCountCfg[1] 
    elseif lockAtttrbuteCount == 2 then -- 已经锁了两条
        needNum = lockNeedItemCountCfg[2]
    elseif lockAtttrbuteCount == 0 then -- 一条都没锁
        needNum = 0
    end
    local ownNum = armyFormationVoApi:getItemCount(lockItemData.type, lockItemData.key)
    -- 道具图标
    local iconSize = 50
    local lockCostItemIcon = G_getItemIcon(lockItemData, iconSize, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
    lockCostItemIcon:setTouchPriority(-(self.layerNum-1)*20-2)
    lockCostItemIcon:setAnchorPoint(ccp(0, 0.5))
    lockCostItemIcon:setPosition(ccp(0, -15))
    lockCostNode:addChild(lockCostItemIcon, 1)
    nodeW = nodeW + iconSize

    -- 消耗数量
    local needNumLb = G_addLb(lockCostNode, ccp(iconSize, -15), getlocal("activity_fqdzz_num", {FormatNumber(ownNum), FormatNumber(needNum)}), G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})
    if ownNum < needNum then
        needNumLb:setColor(G_ColorRed)
    else
        needNumLb:setColor(G_ColorGreenNew)
    end
    nodeW = nodeW + G_getW(needNumLb)    

    lockCostNode:setContentSize(CCSizeMake(nodeW,1))

    -- 训练消耗
    local trainCostNode = CCNode:create()
    trainCostNode:setAnchorPoint(ccp(0.5,0.5))
    self.btnBg:addChild(trainCostNode)

    local nodeW1 = 0
    local trainCostLb = G_addLb(trainCostNode, ccp(10, 25), getlocal("armyFormation_lb_trainCost"), G_getLS(20, 18), {anchorCcp=ccp(0,0.5), childNum=1})

    -- 道具图标
    local trainItemCfg = armyFormationVoApi:getConfig("trainProp")
    local trainItemData = FormatItem(trainItemCfg)[1]
    local needNum1 = trainItemData.num -- 训练需要消耗的道具数量
    local ownNum1 = armyFormationVoApi:getItemCount(trainItemData.type, trainItemData.key)
    -- 道具图标
    local trainCostItemIcon = G_getItemIcon(trainItemData, iconSize, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
    trainCostItemIcon:setTouchPriority(-(self.layerNum-1)*20-2)
    trainCostItemIcon:setAnchorPoint(ccp(0, 0.5))
    trainCostItemIcon:setPosition(ccp(0, -15))
    trainCostNode:addChild(trainCostItemIcon, 1)
    nodeW1 = nodeW1 + iconSize

    -- 消耗数量
    local needNumLb1 = G_addLb(trainCostNode, ccp(iconSize, -15), getlocal("activity_fqdzz_num", {FormatNumber(ownNum1), FormatNumber(needNum1)}), G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})
    if ownNum1 < needNum1 then
        needNumLb1:setColor(G_ColorRed)
    else
        needNumLb1:setColor(G_ColorGreenNew)
    end
    nodeW1 = nodeW1 + G_getW(needNumLb1)    

    trainCostNode:setContentSize(CCSizeMake(nodeW1,1))

    if needNum <= 0 then
        lockCostNode:setPosition(ccp(999999, costNodeY))
        trainCostNode:setPosition(ccp(G_SW/2, costNodeY))
    else
        lockCostNode:setPosition(ccp(G_SW/2 - 135, costNodeY))
        trainCostNode:setPosition(ccp(G_SW/2 + 135, costNodeY))
    end

    local function trainHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        -- 一条都没激活
        if unlockFormationCount <= 0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("armyFormation_lb_noUnlockZhenshi"),28)
            do return end
        end

        -- 锁了属性，但是洗练时需要消耗的锁定道具不够
        if needNum > 0 and ownNum < needNum then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("armyFormation_lb_exchangeTips4"),28)
            do return end
        end

        local function reqCallBack()
            self:refreshUI()
        end
        armyFormationVoApi:washAtttrbute(reqCallBack)
    end

    local function replaceHandler()

        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local function reqCallBack()
            self:refreshUI()
        end
        armyFormationVoApi:replaceZhenshiAtt(reqCallBack)
    end

    -- 是不是有没保存的新阵势属性
    if self.newAttCount > 0 then
        -- 保存阵势
        local replaceBtn = G_addBtn(self.btnBg, self.layerNum, ccp(G_getW(self.btnBg)/2 - 135, btnY), getlocal("armyFormation_lb_btnSave"), "newUI_btn1.png", "newUI_btn1.png", replaceHandler, {anchorCcp=ccp(0.5, 0.5), childNum=2, touchNum=4})
        -- 重新训练
        local trainBtn = G_addBtn(self.btnBg, self.layerNum, ccp(G_getW(self.btnBg)/2 + 135, btnY), getlocal("activity_safeend_tab2"), "newUI_btn2.png", "newUI_btn2.png", trainHandler, {anchorCcp=ccp(0.5, 0.5), childNum=2, touchNum=4})
        if ownNum1 < needNum1 then
            trainBtn:setEnabled(false)
        end
    else
        -- 训练
        local trainBtn = G_addBtn(self.btnBg, self.layerNum, ccp(G_getW(self.btnBg)/2, btnY), getlocal("activity_safeend_tab2"), "newUI_btn2.png", "newUI_btn2.png", trainHandler, {anchorCcp=ccp(0.5, 0.5), childNum=2, touchNum=4})
        if ownNum1 < needNum1 then
            trainBtn:setEnabled(false)
        end
    end
end

-- 属性上锁
function armyFormationZhenshiInfoDialog:lockAttHandler(formationIndex, lockStatus)
    -- 已解锁旗帜的个数是否满足
    local lockAtttrbuteCount = armyFormationVoApi:getLockAtttrbuteCount()
    local unlockFormationCount = armyFormationVoApi:getZhenshiUnlockCount()

    local status = (lockStatus == 0) and 1 or 0
    if lockStatus == 1 then -- 解锁
    else -- 上锁
        -- 是不是没有使用任何属性
        local formationInfo = armyFormationVoApi:getZhenshiInfo(formationIndex)
        if formationInfo[1] == "" then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("armyFormation_lb_noFormationAtt"),28)
            do return end
        end

        if unlockFormationCount - lockAtttrbuteCount < 2 then -- 可以上锁的属性少于两条不能进行锁定操作（为了可以继续随机属性）
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("armyFormation_lb_notEnoughAtt"),28)
            do return end
        end

    end

    local function reqCallBack()
        self:refreshUI()
        if self.callBackFunc then
            self.callBackFunc()
        end
        local tipStr = getlocal("armyFormation_lb_lockTips")
        if lockStatus == 1 then -- 解锁
            tipStr = getlocal("armyFormation_lb_unlockTips")
        end
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tipStr,28)
    end
    armyFormationVoApi:lockAtttrbute(formationIndex, status, reqCallBack)
end

-- 界面刷新
function armyFormationZhenshiInfoDialog:refreshUI()
    if self:checkCanRefresh() == true then
        self:refreshMainContent()
    end
end

function armyFormationZhenshiInfoDialog:dispose()
    G_rj("public/armyFormation/armyFormation_bkg2.jpg")
    G_rj("public/armyFormation/armyFormation_bkg3.png")
    self.newAttTb = nil
    self.newAttCount = nil
    self.formationBg = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    self = nil   
end