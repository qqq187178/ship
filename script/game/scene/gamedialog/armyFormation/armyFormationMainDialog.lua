-- 军阵主界面
armyFormationMainDialog=commonDialog:new()

function armyFormationMainDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/armyFormation/armyFormationImages")
    G_ap("public/armyFormation/armyFormationAttIcon")
    G_ap("public/armyFormation/armyFormationEff1")

    return nc
end

function armyFormationMainDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    -- 背景
    local bkg = G_addSp_noPlist(self.bgLayer, "public/armyFormation/armyFormation_bkg1.jpg", ccp(G_SW*0.5, G_SH-80), {anchorCcp=ccp(0.5, 1), childNum=1})
    self.contentBg = bkg
    -- 玩法说明 i
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-30, G_SH-110), 11, "armyFormation_lb_info", {scale=1, childNum=2})

    -- 兑换道具
    local function exchangeFunc()
        
        local hasAllMax = armyFormationVoApi:checkHasAllMaxFlag()
        local exchangeNeedProp = armyFormationVoApi:getConfig("exchangeNeedProp") -- 兑换需要的道具
        local exchangeProp = armyFormationVoApi:getConfig("exchangeProp") -- 可以兑换出来的道具
        local exchangeNeed = FormatItem(exchangeNeedProp)[1]
        local exchange = FormatItem(exchangeProp)[1]
        local needNum_per = exchangeNeed.num
        local totalCount_origin = armyFormationVoApi:getItemTotalCount(exchangeNeed.type, exchangeNeed.key)
        local totalNeed = armyFormationVoApi:getConfig("maxLvCost") -- 全部升满需要的道具数量
        local leftCount = totalCount_origin - totalNeed
        if hasAllMax == false then-- 还有没满级的旗帜
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("armyFormation_lb_exchangeTips1"),28)
            do return end
        end

        if leftCount < needNum_per then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("armyFormation_lb_exchangeTips2", {exchangeNeed.name, needNum_per, exchange.num, exchange.name}),28)
            do return end
        end

        local maxNum = math.floor(leftCount/needNum_per) -- 最大兑换数量
        local defaultNum = 1 -- 默认兑换数量

        local function selectNumCallBack(num)
            local function confirm()
                local function reqCallback()
                    self:refreshUI()
                end
                armyFormationVoApi:exchangeItem(reqCallback, num)
            end
            -- 二次确认
            if num and num>0 then
                local tipStr = getlocal("armyFormation_lb_exchangeTips3",{num*needNum_per, exchangeNeed.name, num, exchange.name})
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),tipStr,nil,self.layerNum+2)
            end

        end
		-- smallDialog:showSelectNumDialog("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(168, 86, 10, 10),true,self.layerNum+1,getlocal("dailyAnswer_tab1_btn")..getlocal("num"),defaultNum,maxNum,"",selectNumCallBack)
        local costItemTb = {exchangeNeed}
        local costItemNumTb = {needNum_per}
        G_showPropExchangeSD(self.layerNum+1, exchangeProp, costItemTb,costItemNumTb,{callback=selectNumCallBack, maxNum=maxNum, btnLable="code_gift"})
    end
    local exchangeBg = G_addScale9Sp(self.bgLayer, ccp(G_SW-10, 260), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(100, 100), {anchorCcp=ccp(1, 0), opacity=0, layerNum=self.layerNum, touchNum=2, callFun=exchangeFunc})
    -- 可以兑换的道具图标
    local exchangeProp = armyFormationVoApi:getConfig("exchangeProp")
    local propData = FormatItem(exchangeProp)[1]
    local iconSize = 80
    local itemIcon = G_getItemIcon(propData, iconSize, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
    itemIcon:setAnchorPoint(ccp(0.5, 0.5))
    itemIcon:setPosition(getCenterPoint(exchangeBg))
    exchangeBg:addChild(itemIcon, 1)
    -- 文字
    G_addLb(exchangeBg, ccp(G_getW(exchangeBg)/2, 0), getlocal("activity_loversDay_tab2"), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0), childNum=1})


    -- 主体内容
    local function callBackFunc()
        if self and self:checkCanRefresh() == true then
            self:initPlanContent() -- 方案
            self:refreshMainContent()
        end
    end
    armyFormationVoApi:refreshData(callBackFunc)
end

function armyFormationMainDialog:refreshMainContent()
    -- 槽位信息
    if self.slotBg ~= nil and tolua.cast(self.slotBg,"LuaCCScale9Sprite") then
        self.slotBg:removeFromParentAndCleanup(true)
        self.slotBg = nil
    end
    local slotBg = G_addScale9Sp(self.contentBg, ccp(G_getW(self.contentBg)/2, G_getH(self.contentBg)-380), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_getW(self.contentBg), 500), {anchorCcp=ccp(0.5,0.5), opacity=0})
    self.slotBg = slotBg
    local slotPosCfg = {
        ccp(G_getW(slotBg) - 165, G_getH(slotBg)-75),
        ccp(G_getW(slotBg) - 90, G_getH(slotBg)*0.5),
        ccp(G_getW(slotBg) - 165, G_is5x(75, 85)),
        ccp(165, G_is5x(75, 85)),
        ccp(90, G_getH(slotBg)*0.5),
        ccp(165, G_getH(slotBg)-75),
    }
    local flagNums = armyFormationVoApi:getConfig("flagNums") -- 旗帜总数量
    for i=1, flagNums, 1 do
        local iconBg = G_addScale9Sp(slotBg, slotPosCfg[i], "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(150, 150), {anchorCcp=ccp(0.5,0.5), opacity=0})
        -- self:addImprintIcon(i, iconBg)
        -- 槽位当前装配信息弹板
        local function slotInfoHandler(object,name,tag)
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            local function refreshFunc()
                self:refreshUI()
            end
            armyFormationVoApi:showSlotInfoDialog(self.layerNum+1, tag, refreshFunc)
        end        
        local flagIcon = armyFormationVoApi:getFlagIcon(i, iconBg, slotInfoHandler, {layerNum=self.layerNum, touchNum=1, isBig=nil, commonBgVisible=false, scaleValue=0.8})

        -- 可以升级槽位的红点提示
        local flagInfo = armyFormationVoApi:getFlagInfo(i)
        local canLvUp = armyFormationVoApi:checkCanUpgradeSlot(i)
        if canLvUp == true then -- 可以升级
            G_addSp(flagIcon, ccp(110, 105), "newNumBg.png", {anchorCcp=ccp(0.5, 0.5), scale=1})
        elseif flagInfo and (flagInfo[1] == nil or flagInfo[1] == "") then -- 没装配印记
            G_addSp(flagIcon, ccp(110, 105), "newNumBg.png", {anchorCcp=ccp(0.5, 0.5), scale=1})
        end
    end

    -- 阵势信息
    local function zhenshiIconTouch()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        -- 阵势信息弹板
        local function refreshFunc()
            self:refreshUI()
        end
        armyFormationVoApi:showFormationInfoDialog(self.layerNum+1, refreshFunc)
    end
    local zhenshiIcon = armyFormationVoApi:getZhenshiIcon(self.layerNum, 2, zhenshiIconTouch, slotBg, getCenterPoint(slotBg), {isAddEff=true})

    -- 属性总结
    self:addAttributeContent()
        
    -- 升级道具的数量信息
    self:addUpgradeItemInfo(slotBg, ccp(G_getW(slotBg)/2, G_getH(slotBg)+20))
end

-- 升级道具信息
function armyFormationMainDialog:addUpgradeItemInfo(parent, pos)
    local upgradeItemNode = CCNode:create()
    upgradeItemNode:setAnchorPoint(ccp(0.5,0.5))
    parent:addChild(upgradeItemNode)

    local nodeW = 0
    -- 道具图标
    local upgradeItemCfg = armyFormationVoApi:getConfig("upProp")
    local upgradeItemData = FormatItem(upgradeItemCfg)[1]

    local ownNum = armyFormationVoApi:getItemCount(upgradeItemData.type, upgradeItemData.key)
    -- 道具图标
    local iconSize = 50
    local upgradeItemIcon = G_getItemIcon(upgradeItemData, iconSize, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
    upgradeItemIcon:setTouchPriority(-(self.layerNum-1)*20-3)
    upgradeItemIcon:setAnchorPoint(ccp(0, 0.5))
    upgradeItemIcon:setPosition(ccp(0, -15))
    upgradeItemNode:addChild(upgradeItemIcon, 1)
    nodeW = nodeW + iconSize

    -- 消耗数量
    local ownStr = "x"..FormatNumber(ownNum)
    local ownNumLb = G_addLb(upgradeItemNode, ccp(iconSize, -15), ownStr, G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})
    nodeW = nodeW + G_getW(ownNumLb)    

    upgradeItemNode:setContentSize(CCSizeMake(nodeW,1))
    upgradeItemNode:setPosition(pos)
end

-- 属性信息以及按钮
function armyFormationMainDialog:addAttributeContent()
    if self.attBg ~= nil and tolua.cast(self.attBg,"LuaCCScale9Sprite") then
        self.attBg:removeFromParentAndCleanup(true)
        self.attBg = nil
    end

    local attBg = G_addScale9Sp(self.bgLayer, ccp(G_SW*0.5, 10), "armyFormation_titleBg1.png", CCRect(311, 50, 1, 1), CCSizeMake(623, 250), {anchorCcp=ccp(0.5, 0), childNum=2})
    self.attBg = attBg

    -- 标题
    local titleLb = G_addLb(attBg, ccp(G_getW(attBg)/2, G_getH(attBg) - 20), getlocal("armyFormation_lb_attributeTitle"), G_getLS(22, 20), {anchorCcp=ccp(0.5,0.5), childNum=1})

    local allZeroLvFlag = armyFormationVoApi:checkIsZero(true)
    if allZeroLvFlag == true then
        G_addLb(attBg, getCenterPoint(attBg), getlocal("armyFormation_lb_noAttribute"), G_getLS(22, 20), {anchorCcp=ccp(0.5,0.5), childNum=1})
    else
        -- 属性内容
        self:addAttDesc(attBg, ccp(0, 70), 120)
    end

    -- 按钮 一键卸载
    local btnY = 35
    local function batchUnload()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        -- 总等级
        local totalLv = armyFormationVoApi:getFlagTotalLv()
        if totalLv <= 0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("armyFormation_lb_noFlag"),28)
            do return end
        end

        -- 拆卸返还材料的展示弹板
        local itemCfg = armyFormationVoApi:getUpLvPropCfg() -- 返还的道具信息
        local returnCount = armyFormationVoApi:getBatchUnloadGiveBackItemData()
        local itemData = FormatItem(itemCfg)[1]
        itemData.num = returnCount
        local function callBackFunc()
            local function reqCallBack()
                self:refreshUI()
            end
            armyFormationVoApi:unloadAll(reqCallBack)
        end
        armyFormationVoApi:showFlagUnloadDialog(self.layerNum+1, true, callBackFunc, getlocal("armyFormation_lb_batchUnload"), getlocal("armyFormation_lb_batchUnload_desc"), itemData)
    end
    local btnUnload = G_addBtn(attBg, self.layerNum, ccp(G_SW*0.5-135, btnY), getlocal("armyFormation_lb_batchUnload"), "newUI_btn1.png", "newUI_btn1.png", batchUnload, {anchorCcp=ccp(0.5,0.5)})

    -- 按钮 一键强化
    local hasCanUpgradeFlag = armyFormationVoApi:checkHasFlagCanUpgrade()
    local allMax = armyFormationVoApi:checkAllFlagGetMaxLv()
    local function batchUpgrade()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        -- 任意一个位置没装任何印记
        local imprintCount = armyFormationVoApi:equipImprintCount()
        local flagCountTotal = armyFormationVoApi:getFlagTotalCount()
        if imprintCount < flagCountTotal then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("armyFormation_lb_exchangeTips5"),28)
            do return end
        end

        if hasCanUpgradeFlag == false then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("armyFormation_lb_canNotUpgrade"),28)
            do return end
        end

        local function reqCallBack()
            self:refreshUI()
        end
        armyFormationVoApi:upgradeAll(reqCallBack)
    end
    local btnUpgrade = G_addBtn(attBg, self.layerNum, ccp(G_SW*0.5+135, btnY), getlocal("armyFormation_lb_batchUpgrade"), "newUI_btn2.png", "newUI_btn2.png", batchUpgrade, {anchorCcp=ccp(0.5,0.5)})
    if allMax == true then
        btnUpgrade:setEnabled(false)
    else
        if hasCanUpgradeFlag == true then
            G_addSp(btnUpgrade, ccp(G_getW(btnUpgrade), G_getH(btnUpgrade)), "newNumBg.png", {anchorCcp=ccp(0.5, 0.5), scale=1})
        end
    end

end

-- 整体的属性文本
function armyFormationMainDialog:addAttDesc(parent, descTvPos, tvHeight)
    local flagCount = armyFormationVoApi:getConfig("flagNums")
    local showAttCount = 0 -- 判断是不是没有任何需要展示的属性
    for i = 1, flagCount, 1 do
        local descInfo = armyFormationVoApi:getFlagAttDesc(i)
        if descInfo ~= nil then
            showAttCount = showAttCount + 1
            do break end
        end
    end
    local formationAttDescTb = armyFormationVoApi:getFormationAttDesc()
    showAttCount = showAttCount + SizeOfTable(formationAttDescTb)
    if showAttCount <= 0 then
        G_addLb(parent, getCenterPoint(parent), getlocal("armyFormation_lb_noAttribute"), G_getLS(20, 18), {anchorCcp=ccp(0.5,0.5), childNum=1})
        do return end
    end


    local function tvCallBack(...)
        return self:eventHandler_desc(...)
    end
    local hd= LuaEventHandler:createHandler(tvCallBack)
    local descTV =LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_getW(parent),tvHeight),nil)
    descTV:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    descTV:setPosition(descTvPos)
    parent:addChild(descTV,2)
    descTV:setMaxDisToBottomOrTop(80)
end

function armyFormationMainDialog:eventHandler_desc(handler,fn,idx,cel)
    local cellWidth = G_getW(self.attBg)
    local cellHeight = 200
    local fontSize = G_getLS(20, 18)
    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(cellWidth, cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        
        local strCount = armyFormationVoApi:getConfig("flagNums")
        local lbH = 30
        local beginY = cellHeight - 10 - (lbH/2)
        local posTb = {
            ccp(cellWidth*0.25, beginY),
            ccp(cellWidth*0.25, beginY - lbH),
            ccp(cellWidth*0.25, beginY - (lbH*2)),
            ccp(cellWidth*0.75, beginY),
            ccp(cellWidth*0.75, beginY - lbH),
            ccp(cellWidth*0.75, beginY - (lbH*2)),
        }
        local colorTb = {
            ccc3(226, 57, 57),
            ccc3(244, 135, 57),
            ccc3(77, 192, 255),
            ccc3(107, 237, 113),
            ccc3(252, 102, 194),
            ccc3(177, 105, 243),
        }
        for i = 1, strCount, 1 do -- 旗帜属性
            local descInfo = armyFormationVoApi:getFlagAttDesc(i)

            if descInfo then
                local lbNode=CCNode:create()
                lbNode:setAnchorPoint(ccp(0.5,0.5))
                cell:addChild(lbNode)

                local nameStr = descInfo.name
                local valueStr = descInfo.value
                local attStr = descInfo.str

                local nodeW = 0
                -- local nameLb = G_addLb(lbNode, ccp(0, 0), nameStr, fontSize, {anchorCcp=ccp(0, 0.5), childNum=1, fColor=G_subTitleColor})
                -- nodeW = nodeW + G_getW(nameLb)

                -- local valueLb = G_addLb(lbNode, ccp(nodeW, 0), " +"..valueStr, fontSize, {anchorCcp=ccp(0,0.5), childNum=1, fColor=colorTb[i]})
                -- nodeW = nodeW + G_getW(valueLb)

                local attLb = G_addLb(lbNode, ccp(nodeW, 0), attStr, fontSize, {anchorCcp=ccp(0,0.5), childNum=1, fColor=colorTb[i]})
                nodeW = nodeW + G_getW(attLb)

                lbNode:setContentSize(CCSizeMake(nodeW,1))
                lbNode:setPosition(posTb[i])
            else
                G_addLb(cell, posTb[i], getlocal("email_zanwu"), fontSize, {anchorCcp=ccp(0.5,0.5), childNum=1, fColor=colorTb[i]})
            end
        end

        -- 阵势属性
        beginY = beginY - (lbH*3)
        local formationAttDescTb = armyFormationVoApi:getFormationAttDesc()
        for k, v in pairs(formationAttDescTb) do
            local lbNode=CCNode:create()
            lbNode:setAnchorPoint(ccp(0.5,0.5))
            cell:addChild(lbNode)

            local nameStr = v.name
            local valueStr = v.value
            local attStr = v.str

            local nodeW = 0
            local nameLb = G_addLb(lbNode, ccp(0, 0), nameStr, fontSize, {anchorCcp=ccp(0, 0.5), childNum=1, fColor=G_subTitleColor})
            nodeW = nodeW + G_getW(nameLb)

            local valueLb = G_addLb(lbNode, ccp(nodeW, 0), " +"..valueStr, fontSize, {anchorCcp=ccp(0,0.5), childNum=1})
            nodeW = nodeW + G_getW(valueLb)

            lbNode:setContentSize(CCSizeMake(nodeW, 1))
            lbNode:setPosition(ccp(cellWidth*0.5, beginY))

            beginY = beginY - lbH
        end
        
        return cell
    elseif fn=="ccTouchBegan" then
        isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end

-- 方案
function armyFormationMainDialog:initPlanContent()

    if self.comboBoxBtn then
        self.comboBoxBtn:dispose()
    end

    if self.planeBg then
        self.planeBg:removeFromParentAndCleanup(true)
        self.planeBg = nil
    end
    
    self.planeBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png", CCRect(5, 5, 2, 2), function()end)
    self.planeBg:setContentSize(CCSize(320, 80))
    self.planeBg:setAnchorPoint(ccp(0.5, 0))
    self.planeBg:setPosition(G_getW(self.contentBg)/2, G_getH(self.contentBg) - 100)
    self.planeBg:setOpacity(0)
    self.contentBg:addChild(self.planeBg, 2)
    
    -- 方案选择
    local lvW = 320
    local nameList, idList = armyFormationVoApi:getPlanNameList()
    local function selectHandler(selectIdx)
        local function requestCallBack()
            if self:checkCanRefresh() == true then
                self:refreshMainContent()
                self:initPlanContent()
            end
        end
        armyFormationVoApi:selectPlan(requestCallBack,selectIdx)
    end
    local selectPlanId = armyFormationVoApi:getUsingPlanIndex()
    local listParams = {showProNum = 2, pos = {G_getW(self.planeBg)/2 - lvW/2, 0}, parent = self.planeBg}
    listParams.picName = {"comboBox_blackBg.png", "armyFormation_btn_dropDown.png", "armyFormation_btn_dropDown.png"}
    self.comboBoxBtn = G_createComboBoxBtn(nil, nameList, selectHandler, self.layerNum, selectPlanId == 0 and 1 or selectPlanId, idList, lvW, nil, nil, 1, listParams)
    
    --强度值
    local function clickPowerHandler()
        if G_checkClickEnable() == false then
            do
                return
            end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        
    end
    local planPowerBg = G_addScale9Sp(self.planeBg, ccp(G_getW(self.planeBg)/2, G_getH(self.planeBg)/4*3), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_getW(self.planeBg), 40), {anchorCcp=ccp(0.5,0.5), opacity=0, layerNum=self.layerNum, touchNum=6, callFun=clickPowerHandler})

    local QDValue = armyFormationVoApi:getPlanPower(selectPlanId) -- 当前选中方案的强度值
    local planPowerLb = GetTTFLabelWrap(getlocal("tactical_total_strong", {QDValue}), G_getLS(20, 18), CCSizeMake(planPowerBg:getContentSize().width - 50, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter, "Helvetica-Bold")
    planPowerLb:setPosition(getCenterPoint(planPowerBg))
    planPowerBg:addChild(planPowerLb)
    self.planPowerLb = planPowerLb
end

-- 界面刷新
function armyFormationMainDialog:refreshUI()
    if self:checkCanRefresh() == true then
        self:refreshMainContent()
        if self.planPowerLb and tolua.cast(self.planPowerLb, "CCLabelTTF") then
            local selectPlanId = armyFormationVoApi:getUsingPlanIndex()
            local QDValue = armyFormationVoApi:getPlanPower(selectPlanId) -- 当前选中方案的强度值
            self.planPowerLb:setString(getlocal("tactical_total_strong", {QDValue}))
        end
    end
end

function armyFormationMainDialog:tick()
    
end

function armyFormationMainDialog:dispose()
    G_rp("public/armyFormation/armyFormationImages")
    G_rp("public/armyFormation/armyFormationAttIcon")
    G_rp("public/armyFormation/armyFormationEff1")
    G_rj("public/armyFormation/armyFormation_bkg1.jpg")
    self.planeBg = nil
    self.contentBg = nil
    self.planPowerLb = nil
    self.attBg = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    self = nil   
end