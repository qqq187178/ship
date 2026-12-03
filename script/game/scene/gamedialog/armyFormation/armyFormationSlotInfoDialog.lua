-- 单个旗帜信息展示面板
armyFormationSlotInfoDialog=commonDialog:new()

function armyFormationSlotInfoDialog:new(layerNum, posNum, callBackFunc)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    nc.layerNum=layerNum
    nc.posNum=posNum -- 哪个槽位
    nc.callBackFunc=callBackFunc -- 刷新回调
    nc.isUpgradeFlag=false -- 播放升级动画的判断标识
    nc.refreshTime=0 -- 判断是不是第一次打开界面

    return nc
end

function armyFormationSlotInfoDialog:initTableView()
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
    G_addLb(titleBg, ccp(G_getW(titleBg)/2, 60), getlocal("armyFormation_lb_flagUpgrade"), G_getLS(24, 22), {anchorCcp=ccp(0.5,0.5), childNum=1, fColor=G_subTitleColor})
    -- 主体内容
    self:initMainContent()
end

function armyFormationSlotInfoDialog:initMainContent()
    self.tvW=G_SW
    self.tvH=G_SH

    local cellH=self.tvH
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,0), nil, CCSizeMake(self.tvW, self.tvH), callFun, callFun2, cellH, 1, {childNum=2})
end

function armyFormationSlotInfoDialog:tvHandler(cell,idx,cellH)
    local flagInfo = armyFormationVoApi:getFlagInfo(self.posNum)
    local flagLv = flagInfo[2] or 0 -- 当前旗帜等级
    local flagCfg = armyFormationVoApi:getFlagCfg(self.posNum)
    local maxLv = SizeOfTable(flagCfg) - 1 -- 旗帜最大等级 （默认0级）

    local function changeImprint()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        -- 选择印记的界面
        local function changeCallBack()
            self:refreshUI()
            if self.callBackFunc then -- 刷新外层界面
                self.callBackFunc()
            end
        end
        armyFormationVoApi:showFlagImprintChangeDialog(self.layerNum+1, self.posNum, changeCallBack)
    end

    -- 印记信息
    local flagFrame = G_addSp(cell, ccp(150, cellH/2 + 50), "armyFormation_equipBg.png", {anchorCcp=ccp(0.5, 0.5), childNum=1})
    local flagIcon = armyFormationVoApi:getFlagIcon(self.posNum, flagFrame, changeImprint, {layerNum=self.layerNum, touchNum=1, isBig=true, commonBgVisible=false, scaleValue=1, showLvEff=self.isUpgradeFlag})
    -- 按钮 拆卸（旗帜等级还原到初始值）
    local function resetFunc()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local itemCfg = armyFormationVoApi:getUpLvPropCfg() -- 返还的道具信息
        local returnCount = armyFormationVoApi:getUnloadGiveBackItemData(self.posNum, flagLv)
        local itemData = FormatItem(itemCfg)[1]
        itemData.num = returnCount

        local function callBack()
            local function reqCallBack()
                if self.callBackFunc then
                    self.callBackFunc()
                end
                self:refreshUI()
            end

            armyFormationVoApi:unload(self.posNum, reqCallBack)
        end

        armyFormationVoApi:showFlagUnloadDialog(self.layerNum+1, false, callBack, getlocal("armyFormation_lb_flagUnload"), getlocal("armyFormation_lb_flagUnload_desc"), itemData)
    end
    local btnReset = G_addBtn(flagFrame, self.layerNum, ccp(G_getW(flagFrame)/2, 70), getlocal("armyFormation_lb_btnReset"), "armyFormation_btn_unload.png", "armyFormation_btn_unload.png", resetFunc, {anchorCcp=ccp(0.5, 1), childNum=2, touchNum=1})
    if flagLv <= 0 then
        btnReset:setEnabled(false)
    end

    local beginX = 285

    -- 属性信息（当前等级、下一等级）
    local attBg = G_addSp_noPlist(cell, "public/armyFormation/armyFormation_SD_bkg2.png", ccp(beginX+40, cellH/2), {anchorCcp=ccp(0, 0.5), childNum=1, opacity=0})
    if self.refreshTime <= 0 then
        local function moveCallBack()
            self:addAttInfo(attBg)
        end
        local move=CCMoveTo:create(0.4, ccp(beginX, cellH/2))
        local fadeIn=CCFadeIn:create(0.4)
        local spawn=CCSpawn:createWithTwoActions(move,fadeIn)
        local callFunc=CCCallFuncN:create(moveCallBack)
        local seq = G_getActionSequence({spawn,callFunc})
        attBg:runAction(seq)

    else
        attBg:setPosition(beginX, cellH/2)
        attBg:setOpacity(255)
        self:addAttInfo(attBg)
    end


    if self.isUpgradeFlag == true then -- 重置播放动画的标识
        self.isUpgradeFlag = false
    end
    -- 等级、名字
    local topTitleBg = G_addSp(cell, ccp(beginX, attBg:getPositionY()+G_getH(attBg)/2+3), "armyFormation_lvBg.png", {anchorCcp=ccp(0, 0), childNum=1, opacity=0})
    if self.refreshTime <= 0 then
        local fadeIn=CCFadeIn:create(0.4) -- 渐显
        local seq_titleBg = G_getActionSequence({fadeIn})
        topTitleBg:runAction(seq_titleBg)
    else
        topTitleBg:setOpacity(255)
    end

    local lvStr = G_LV()..flagLv
    local nameStr
    if flagInfo[1] == "" then
        nameStr = getlocal("email_zanwu")
    else
        nameStr = armyFormationVoApi:getImprintNameById(flagInfo[1])
    end
    local lvLb = G_addLb(topTitleBg, ccp(28, G_getH(topTitleBg)/2), lvStr, G_getLS(18, 16), {anchorCcp=ccp(0.5, 0.5), childNum=1, fColor=ccc3(243, 209, 92)})
    local nameLb = G_addLb(topTitleBg, ccp(65, G_getH(topTitleBg)/2), nameStr, G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})

    -- 按钮 更换印记
    local btnY = 40
    local btnChangeImprint, menuChangeImprint = G_addBtn(cell, self.layerNum, ccp(G_SW/2 - 140, btnY), getlocal("armorMatrix_change"), "newUI_btn1.png", "newUI_btn1.png", changeImprint, {anchorCcp=ccp(0.5, 0.5), childNum=2, touchNum=4})

    -- 按钮 强化旗帜
    if flagLv >= maxLv then -- 满级
        menuChangeImprint:setPositionX(G_SW/2)
    else
        local function upgradeFunc()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            local imprintId = armyFormationVoApi:getEquipImprintId(self.posNum)
            if imprintId == nil then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("armyFormation_tips_equipNoImprint"),28)
                do return end
            end

            local function upgradeCallBack()
                self.isUpgradeFlag = true
                self:refreshUI()
                if self.callBackFunc then -- 刷新外层界面
                    self.callBackFunc()
                end
            end
            armyFormationVoApi:upgrade(self.posNum, upgradeCallBack)
        end

        -- 升级按钮
        local btnUpgrade = G_addBtn(cell, self.layerNum, ccp(G_SW/2 + 140, btnY), getlocal("upgrade"), "newUI_btn2.png", "newUI_btn2.png", upgradeFunc, {anchorCcp=ccp(0.5, 0.5), childNum=2, touchNum=4})
        -- 消耗材料的展示
        local nextLv = flagLv + 1
        local flagCfg = armyFormationVoApi:getFlagCfg(self.posNum, nextLv)
        if flagCfg and flagCfg.needProp then
            local costData = FormatItem(flagCfg.needProp)[1]
            local needNum = costData.num
            local ownNum = armyFormationVoApi:getItemCount(costData.type, costData.key)
            
            local costNode=CCNode:create()
            costNode:setAnchorPoint(ccp(0.5,0.5))
            btnUpgrade:addChild(costNode)

            local nodeW = 0
            -- 道具图标
            local iconSize = 30
            local itemIcon = G_getItemIcon(costData, iconSize, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
            itemIcon:setTouchPriority(-(self.layerNum-1)*20-2)
            itemIcon:setAnchorPoint(ccp(0, 0.5))
            itemIcon:setPosition(ccp(0, 0))
            costNode:addChild(itemIcon, 1)
            nodeW = nodeW + iconSize
            -- 消耗数量
            local needNumLb = G_addLb(costNode, ccp(iconSize, 0), getlocal("activity_fqdzz_num", {FormatNumber(ownNum), FormatNumber(needNum)}), G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})
            if ownNum < needNum then
                needNumLb:setColor(G_ColorRed)
                btnUpgrade:setEnabled(false)
            else
                needNumLb:setColor(G_ColorGreenNew)
            end
            nodeW = nodeW + G_getW(needNumLb)

            costNode:setContentSize(CCSizeMake(nodeW,1))
            costNode:setPosition(ccp(G_getW(btnUpgrade)/2, G_getH(btnUpgrade) + 20))
        end
    end
    self.refreshTime = self.refreshTime + 1
end

-- 旗帜属性信息
function armyFormationSlotInfoDialog:addAttInfo(parent)
    local flagInfo = armyFormationVoApi:getFlagInfo(self.posNum)
    local imprintId = flagInfo[1] -- 印记
    local flagLv = flagInfo[2] or 0 -- 当前旗帜等级
    local flagCfg = armyFormationVoApi:getFlagCfg(self.posNum)
    local maxLv = SizeOfTable(flagCfg) - 1 -- 旗帜最大等级 （默认0级）
    local fontSize = G_getLS(20, 18)

    if imprintId == "" then -- 没装配印记
        G_addLb(parent, getCenterPoint(parent), getlocal("armyFormation_lb_noEquipImprint"), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=1})
        do return end
    end

    local sx = 15
    local lbBeginX = 30
    
    -- 当前等级属性信息
    local txtBgCur = G_addSp(parent, ccp(sx, G_getH(parent) - 40), "armyFormation_titleBg2.png", {anchorCcp=ccp(0, 1), childNum=1})
    local curLvTitle = G_addLb(txtBgCur, ccp(15, G_getH(txtBgCur)/2), getlocal("newUI_speed_lb30"), G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})
    local attData = armyFormationVoApi:getFlagAttDesc(self.posNum, flagLv)
    if attData then
        local nameStr = attData.name
        local valueStr = attData.value
        local attStr = attData.str

        -- local nameLb = G_addLb(parent, ccp(lbBeginX, G_getH(parent) - 110), nameStr, fontSize, {anchorCcp=ccp(0, 0.5), childNum=1, fColor=G_subTitleColor})
        -- local valueLb = G_addLb(parent, ccp(nameLb:getPositionX() + G_getW(nameLb) + 10, nameLb:getPositionY()), "+"..valueStr, fontSize, {anchorCcp=ccp(0,0.5), childNum=1, fColor=G_subTitleColor})
        -- local attLb = G_addLb(parent, ccp(lbBeginX, G_getH(parent) - 110), attStr, fontSize, {anchorCcp=ccp(0, 0.5), childNum=1, fColor=G_subTitleColor})
        local attLb = G_addWrapLb(parent, ccp(lbBeginX, G_getH(parent) - 110), attStr, fontSize, G_getW(parent) - lbBeginX - 10, {anchorCcp=ccp(0,0.5), childNum=1, fColor=G_subTitleColor})
    end

    if flagLv >= maxLv then -- 等级达到上限
    else
        -- 箭头
        local arrowSp = G_addSp(parent, ccp(G_getW(parent)/2, G_getH(parent) - 155), "armyFormation_icon_upgrade.png", {anchorCcp=ccp(0.5, 1), childNum=1})
        if self.isUpgradeFlag == true then
            local effSp1 = G_addOneEff(parent, getCenterPoint(parent), 10, "armyForamtion_upLvEff_", {delay = 0.1, isOne=true, childNum=2})
            G_setBlendFunc(effSp1, GL_SRC_ALPHA, GL_ONE)    
        end

        -- 下一等级
        local txtBgNext = G_addSp(parent, ccp(sx, G_getH(parent) - 260), "armyFormation_titleBg2.png", {anchorCcp=ccp(0, 1), childNum=1})
        local nextLvTitle = G_addLb(txtBgNext, ccp(15, G_getH(txtBgCur)/2), getlocal("newUI_speed_lb24"), G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})
        local nextAttData = armyFormationVoApi:getFlagAttDesc(self.posNum, flagLv+1)
        if nextAttData then
            local nameStr = nextAttData.name
            local valueStr = nextAttData.value
            local attStr = nextAttData.str

            -- local nameLb = G_addLb(parent, ccp(lbBeginX, G_getH(parent) - 335), nameStr, fontSize, {anchorCcp=ccp(0, 0.5), childNum=1, fColor=G_subTitleColor})
            -- local valueLb = G_addLb(parent, ccp(nameLb:getPositionX() + G_getW(nameLb) + 10, nameLb:getPositionY()), "+"..valueStr, fontSize, {anchorCcp=ccp(0,0.5), childNum=1, fColor=G_subTitleColor})
            -- local attLb = G_addLb(parent, ccp(lbBeginX, G_getH(parent) - 335), attStr, fontSize, {anchorCcp=ccp(0, 0.5), childNum=1, fColor=G_subTitleColor})
            local attLb = G_addWrapLb(parent, ccp(lbBeginX, G_getH(parent) - 335), attStr, fontSize, G_getW(parent) - lbBeginX - 10, {anchorCcp=ccp(0,0.5), childNum=1, fColor=G_subTitleColor})

        end
    end
end

-- 界面刷新
function armyFormationSlotInfoDialog:refreshUI()
    if self:checkCanRefresh() == true and self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function armyFormationSlotInfoDialog:dispose()
    G_rj("public/armyFormation/armyFormation_bkg2.jpg")
    G_rj("public/armyFormation/armyFormation_SD_bkg2.png")
    self.tvW = nil 
    self.tvH = nil
    self.tv = nil
    self.isUpgradeFlag = false
    self.refreshTime = 0
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    self = nil   
end