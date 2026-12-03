-- 间谍系统 情报员升级、洗练界面
spyTrainDialog=commonDialog:new()

function spyTrainDialog:new(spyIdx)
    local nc={
        btnLayerNum=11,
    }
    setmetatable(nc,self)
    self.__index=self

    nc.spyIdx = spyIdx -- 默认的间谍Idx
    nc.pageIdx = nil -- 第几页
    nc.pageList = {}
    nc.tabIdx = {} -- 每个页的tabIdx 1=训练 2=洗练
    nc.operateFlag = nil
    nc.lastCurAttInfo = nil
    nc.washType = 1 -- 洗练类型 1=普通 2=精英 （根据选择不同的道具）

    G_ap("public/spy/spyImages")
    G_ap("public/spy/spyTrainImage")
    G_ap("public/spy/spyRoleImage")
    G_ap("public/spy/spyActionImage")
    G_ap("public/spy/spyRoleTrainImage")

    return nc
end

function spyTrainDialog:dispose()
    base:removeFromNeedRefresh(self)

    if self.operateFlag == true then
        eventDispatcher:dispatchEvent("spy.main.refresh")
    end

    self.lastCurAttInfo = nil

    self.layerNum = nil

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end

    self = nil

    G_rp("public/spy/spyImages")
    G_rp("public/spy/spyTrainImage")
    G_rp("public/spy/spyRoleImage")
    G_rp("public/spy/spyActionImage")
    G_rp("public/spy/spyRoleTrainImage")
end

function spyTrainDialog:initTableView()
    if self.specialTabBtn then
        self.specialTabBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    end
    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    end
    self.panelLineBg:setVisible(false)

    self.spyList = spyVoApi:getCanTrainSpyList()
    for k, v in pairs(self.spyList) do
        if v == self.spyIdx then
            self.pageIdx = k
        end
    end
    self.maxSpyNum = #self.spyList

    -- 底图
    G_addSp_noPlist(self.bgLayer, "public/spy/spy_trainBg.jpg", ccp(G_SW*0.5, G_SH-80), {anchorCcp=ccp(0.5, 1), childNum=0})
    -- i
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-44, G_SH-128), 4, "spy_train_info",{touchNum=5, childNum=3})

    self:switchPageLayer()

    if self.maxSpyNum > 1 then
        -- 左右切换按钮
        local function changePage(a, b, tag)
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            self:removeInfoPanel() -- 移除技能信息弹板
            local temp 
            if tag == 1 then -- 左
                self:toLeftPage()
            elseif tag == 2 then -- 右
                self:toRightPage()
            end

            self:switchPageLayer()
        end
        local arrowY = G_SH - 470
        local arrowL = G_addSp(self.bgLayer, ccp(40, arrowY), "spy_train_arrow2.png", {anchorCcp=ccp(0.5, 0.5), childNum=4, layerNum=self.layerNum, touchNum=3, callFun=changePage, tag=1,})
        arrowL:setRotation(180)
        local arrowR = G_addSp(self.bgLayer, ccp(G_SW-40, arrowY), "spy_train_arrow2.png", {anchorCcp=ccp(0.5, 0.5), childNum=4, layerNum=self.layerNum, touchNum=3, callFun=changePage, tag=2})
    end

    base:addNeedRefresh(self)
end

function spyTrainDialog:refreshShowInfo()
    
    local pageLayer = self.pageList[self.pageIdx]
    if G_isNull(pageLayer) == true then
        do return end
    end

    local roleLayer = tolua.cast(pageLayer:getChildByTag(101),"CCLayer")
    if roleLayer ~= nil then
        roleLayer:removeFromParentAndCleanup(true)
        roleLayer = nil
    end

    local nodeW, nodeH = G_SW, G_SH
    roleLayer = CCLayer:create()
    roleLayer:setContentSize(CCSizeMake(nodeW, nodeH))
    roleLayer:setPosition(0,0)
    roleLayer:setTag(101)
    pageLayer:addChild(roleLayer, 1)

    local spyCfg = spyVoApi:getSpyCfg(self.spyIdx)
    local nameStr, picStr = spyVoApi:getSpyNameStr(self.spyIdx), "spy_train_role"..self.spyIdx..".png"
    local strength = spyVoApi:getSpyStrength(self.spyIdx)

    local rolePosY = nodeH-G_is5x(250, 200)
    if G_SH > 1136 then
        rolePosY = rolePosY - 70
    end
    -- 形象
    self.roleSp = G_addSp(roleLayer, ccp(nodeW/2, rolePosY), picStr, {anchorCcp=ccp(0.5, 1), noTouch=true, childNum=1})
    -- 名字
    local nameBg = G_addSp(roleLayer, ccp(nodeW/2, nodeH-G_is5x(200, 150)), "spy_spyNameBg.png", {noTouch=true, anchorCcp=ccp(0.5, 0),childNum=3})
    local nameLb = G_addWrapLb(nameBg,ccp(G_getW(nameBg)/2, G_getH(nameBg)/2),nameStr,G_getLS(24,20),200, {anchorCcp=ccp(0.5, 0.5),lbType="center",lbTypeV="center",isBold=true})

    G_addLb(roleLayer,ccp(G_getPx(nameBg), G_getPy(nameBg)),getlocal("warAirShip_streng_qd",{spyVoApi:getSpyStrength(self.spyIdx)}),G_getLS(22,18), {anchorCcp=ccp(0.5, 1), fColor=G_subTitleColor, boldFlag=true, tag=789})
    self:refreshPowerLb()

    -- 品质
    local quality = spyCfg.quality
    local qSp = G_addSp(roleLayer, ccp(100, nodeH-160), "spy_quality"..quality..".png", {anchorCcp=ccp(0.5, 0.5), noTouch=true, childNum=5})
    if quality == 5 then
        G_addOneEff(qSp, ccp(88,G_getH(qSp)-72), 10, "spy_eff_quality"..quality.."_", {blendInfo={GL_SRC_ALPHA,GL_ONE}, delay = 0.1, anchorCcp=ccp(0.5, 0.5), childNum=1})
    end
    -- 技能
    local cData, sData = spyVoApi:getSkillInfo(spyCfg.skill)
    local skillBg = G_addSp(roleLayer, ccp(G_is5x(85,110), G_getPy(self.roleSp)-G_is5x(450,350)), "spy_skillIcon_bg.png", {noTouch=true, anchorCcp=ccp(0.5, 0), childNum=3})
    local function showSkillInfo()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:addInfoPanel()
    end
    G_addSp(skillBg, getCenterPoint(skillBg), cData[1], {anchorCcp=ccp(0.5, 0.5), scale=0.8, layerNum=self.layerNum, touchNum=4, callFun=showSkillInfo})
    
    self:refreshBotContent()
end

function spyTrainDialog:addInfoPanel()
    if self.skillPanel and G_isNull(self.skillPanel) == false then
        do return end
    end

    self.skillPanel = CCLayer:create()
    self.skillPanel:setAnchorPoint(ccp(0,0))
    self.skillPanel:setPosition(0, 0)
    self.bgLayer:addChild(self.skillPanel, 4)

    local spyCfg = spyVoApi:getSpyCfg(self.spyIdx)
    local skillId = spyCfg.skill

    local cData, skillData = spyVoApi:getSkillInfo(skillId)
    local lbSize = G_getLS(18,16)

    local panelBg = G_addScale9Sp(self.skillPanel, ccp(G_SW/2, 0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0.5, 0), childNum=2, layerNum=self.layerNum, touchNum=6, callFun=function()end})
    panelBg:setVisible(false)

    --技能底板
    local skillDescBg = G_addScale9Sp(self.skillPanel, ccp(145, G_SH/2), "spy_skillDesc.png", CCRect(0, 139, 405, 1), CCSizeMake(405, G_getLS(500,700)), {anchorCcp=ccp(0, 0.5), childNum=10, layerNum=self.layerNum, touchNum=7, callFun=function()end})

    local function clickHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:removeInfoPanel()
    end
    G_addBtn(skillDescBg, self.layerNum, ccp(G_getW(skillDescBg)-33, G_getH(skillDescBg)-40), nil, "newUI_closeBtn4.png", "newUI_closeBtn4.png", clickHandler, {useBtn6=true, anchorCcp=ccp(0.5,0.5), touchNum=8, scale=1.1})

    -- 图标
    local iconW = 70
    local skillIcon = G_addSp(skillDescBg, ccp(55, G_getH(skillDescBg)-65), cData[1], {anchorCcp=ccp(0.5, 0.5), noTouch=true})
    skillIcon:setScale(70/G_getW(skillIcon))
    -- 名字
    local nameStr, descStr, unlockDescStr = spyVoApi:getSkillNameAndDesc(skillId)
    G_addWrapLb(skillDescBg,ccp(G_getPx(skillIcon)+iconW/2+20, G_getPy(skillIcon)), nameStr, lbSize+2,240, {fColor=G_subTitleColor,anchorCcp=ccp(0,0.5),lbType="left",lbTypeV="center"})

    local lbX = G_getPx(skillIcon)-iconW/2
    local posY = G_getPy(skillIcon)-iconW/2-10
    local skillListCfg = spyVoApi:getCfg("skill")[skillId]
    local cellWidth = G_getW(skillDescBg) - lbX*2
    local cellHeight = 0
    for k, v in pairs(skillListCfg) do

        local lvLb = G_addLb(skillDescBg, ccp(lbX-5, posY), G_LV()..v.lv, lbSize, {anchorCcp=ccp(0, 1), childNum=2})
        cellHeight = G_getH(lvLb)

        local _, descStr, unlockDescStr = spyVoApi:getSkillNameAndDesc(skillId,v.lv)
        if v.lv > skillData[1] then
            local unlockLb = G_addWrapLb(skillDescBg, ccp(G_getPx(lvLb)+G_getW(lvLb)+10, G_getPy(lvLb)-G_getH(lvLb)/2), unlockDescStr, 
            lbSize, cellWidth-G_getW(lvLb), {anchorCcp=ccp(0, 0.5), childNum=2, fColor=G_ColorRedFlower})
            cellHeight = G_getH(unlockLb)
            unlockLb:removeFromParentAndCleanup(true)
        end

        cellHeight = cellHeight + 5

        local skillDescLb = G_addWrapLb(skillDescBg,ccp(lbX, G_getPy(lvLb)-G_getH(lvLb)-5), descStr, lbSize,360, {anchorCcp=ccp(0,1),lbType="left",lbTypeV="top"})
        if v.lv == skillData[1] then
            lvLb:setColor(G_ColorEquipGreen)
            skillDescLb:setColor(G_ColorEquipGreen)
        end

        cellHeight = cellHeight + G_getH(skillDescLb) + 10
         
        lvLb:removeFromParentAndCleanup(true)
        skillDescLb:removeFromParentAndCleanup(true)

        do break end
    end
    
    
    local tvNum = SizeOfTable(skillListCfg)
    local function tvCallBack(handler, fn, idx, cel)
        if fn=="numberOfCellsInTableView" then
            return tvNum
        elseif fn=="tableCellSizeForIndex" then
            return  CCSizeMake(cellWidth, cellHeight)
        elseif fn=="tableCellAtIndex" then
            
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local v = skillListCfg[idx+1]

            local lvLb = G_addLb(cell, ccp(-5, cellHeight-5), G_LV()..v.lv, lbSize, {anchorCcp=ccp(0, 1), childNum=2})
            local _, descStr, unlockDescStr = spyVoApi:getSkillNameAndDesc(skillId,v.lv)
            if v.lv > skillData[1] then
                G_addWrapLb(cell, ccp(G_getPx(lvLb)+G_getW(lvLb)+10, G_getPy(lvLb)-G_getH(lvLb)/2), unlockDescStr, 
                lbSize, cellWidth-G_getW(lvLb), {anchorCcp=ccp(0, 0.5), childNum=2, fColor=G_ColorRedFlower})
            end
            local skillDescLb = G_addWrapLb(cell,ccp(0, 5), descStr, lbSize, 360, {anchorCcp=ccp(0,0),lbType="left",lbTypeV="bottom"})
            if v.lv == skillData[1] then
                lvLb:setColor(G_ColorEquipGreen)
                skillDescLb:setColor(G_ColorEquipGreen)
            end

            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end
    local hd= LuaEventHandler:createHandler(tvCallBack)
    local tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(cellWidth, posY),nil)
    tv:setTableViewTouchPriority(-(self.layerNum-1)*20-7)
    tv:setPosition(lbX,0)
    tv:setMaxDisToBottomOrTop(50)
    skillDescBg:addChild(tv)
end

function spyTrainDialog:removeInfoPanel()
    if self.skillPanel and G_isNull(self.skillPanel) == false then
        self.skillPanel:removeFromParentAndCleanup(true)
        self.skillPanel = nil
    end
end

function spyTrainDialog:refreshBotContent()

    local pageLayer = self.pageList[self.pageIdx]
    if G_isNull(pageLayer) == true then
        do return end
    end

    local tabLayer = tolua.cast(pageLayer:getChildByTag(102),"CCLayer")
    if tabLayer ~= nil then
        tabLayer:removeFromParentAndCleanup(true)
        tabLayer = nil
    end

    self.bottomWidth = G_SW
    self.bottomHeight = 410

    tabLayer = CCLayer:create()
    tabLayer:setContentSize(CCSizeMake(self.bottomWidth, self.bottomHeight))
    tabLayer:setPosition(0,0)
    tabLayer:setTag(102)
    pageLayer:addChild(tabLayer, 2)

    G_addScale9Sp(tabLayer, ccp(self.bottomWidth/2, self.bottomHeight), "spy_train_bottomBg.png", CCRect(0, 330, 640, 1), CCSizeMake(G_SW, 410), {anchorCcp=ccp(0.5, 1), childNum=0})

    local tabNum = 2
    local tabItemTb = {}
    local function onClickTab(tag)
        PlayEffect(audioCfg.mouseClick)
        if self:getCurBottomInfoLayer(tag) == nil then
            local layer = CCLayer:create()
            layer:setTag(200+tag)
            layer:setContentSize(CCSizeMake(self.bottomWidth, self.bottomHeight-60))
            tabLayer:addChild(layer,1)
            if self:getTabIdx() == tag then
                layer:setPosition(0,0)
                layer:setVisible(true)
            else
                layer:setPosition(-9999,-9999)
                layer:setVisible(false)
            end

            if tag == 1 then
                self:initLvUpInfo()
            else
                self:initRefineInfo()
            end

            -- 按钮 查看此间谍所有属性加成
            local function btnFunc()
                local totalPower = spyVoApi:getSpyStrength(self.spyIdx)
                local attList = spyVoApi:getSpyAttInfo(self.spyIdx,nil,nil,true)
                spyVoApi:showTotalAttSD(self.layerNum+1,totalPower,attList)
            end
            local btnItem = G_addBtn(layer, self.layerNum, ccp(0,0), nil, "spy_train_arrow1.png","spy_train_arrow1.png", btnFunc, {useBtn6=true, anchorCcp=ccp(0.5,0.5), childNum=3, touchNum=5})
            btnItem:setPosition(60, 50)
        end

        if self:getTabIdx() ~= tag then
            for k,v in pairs(tabItemTb) do
                local tabBtnLabel=tolua.cast(v:getChildByTag(31),"CCLabelTTF")
                if v:getTag()==tag then
                    v:setEnabled(false)
                    self:setTabIdx(tag)
                else
                    v:setEnabled(true)
                end
            end
            for i = 1, tabNum, 1 do
                local layer = self:getCurBottomInfoLayer(i)
                if layer then
                    if i == tag then
                        layer:setPosition(0,0)
                        layer:setVisible(true)
                    else
                        layer:setPosition(-9999,-9999)
                        layer:setVisible(false)
                    end
                end
            end
            self:refreshPowerLb()
        end
    end
    local pic1, pic2 = "spy_train_tab1.png", "spy_train_tab2.png"
    local posXTb = G_getIconSequencePosx(2,280,self.bottomWidth/2,tabNum)
    local tabArray = CCArray:create()
    for k = 1, tabNum, 1 do

        local selectN = CCSprite:createWithSpriteFrameName(pic1)
        local selectS = CCSprite:createWithSpriteFrameName(pic2)
        local selectD = CCSprite:createWithSpriteFrameName(pic2)
        local tabItem = CCMenuItemSprite:create(selectN,selectS,selectD)
        tabItem:registerScriptTapHandler(onClickTab)
        tabItem:setAnchorPoint(ccp(0.5,1))
        tabItem:setPosition(posXTb[k],self.bottomHeight-4.5)
        tabItem:setTag(k)
        tabItem:setEnabled(k~=self:getTabIdx())
        tabArray:addObject(tabItem)

        local tabStr = getlocal("spy_train_tab"..k)
        local lb = G_addWrapLb(tabItem, ccp(G_getW(tabItem)/2,G_getH(tabItem)/2), tabStr, G_getLS(22,18), G_getW(tabItem), {tag = 31, anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

        tabItemTb[k] = tabItem
    end
    local tabMenu = CCMenu:createWithArray(tabArray)
    tabMenu:setPosition(ccp(0,0))
    tabMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    tabLayer:addChild(tabMenu,1)

    onClickTab(1)
end

-- 升级
function spyTrainDialog:initLvUpInfo()

    local lvInfoLayer = self:getCurBottomInfoLayer(1)

    if G_isNull(lvInfoLayer) == true then
        do return end
    end

    local layer = tolua.cast(lvInfoLayer:getChildByTag(300),"CCLayer")
    
    if layer ~= nil then
        layer:removeFromParentAndCleanup(true)
        layer = nil
    end

    layer = CCLayer:create()
    layer:setContentSize(CCSizeMake(G_getW(lvInfoLayer),G_getH(lvInfoLayer)))
    layer:setPosition(0,0)
    layer:setTag(300)
    lvInfoLayer:addChild(layer,1)

    local spyInfo = spyVoApi:getSpyInfo(self.spyIdx)

    if spyInfo == nil then
        do return end
    end

    local trialStatus, leftTrialNum, maxTrialNum = spyVoApi:getTrialStatus(self.spyIdx)

    if trialStatus ~= 4 then
        do return end
    end

    local lvUpCfg = FormatItem(spyVoApi:getCfg("upgradeProp"),nil,true)
    local posXTb = G_getIconSequencePosx(2,100,G_SW/2-20,#lvUpCfg)
    for k, v in pairs(lvUpCfg) do
        local propItem = v
        local propSp = G_addItem(layer, self.layerNum, ccp(posXTb[k],G_SH-95), 40, propItem, {anchorCcp=ccp(0.5,0.5), touchNum=5, childNum=1, isNoBg=true})
        G_addLb(layer,ccp(G_getPx(propSp)+22, G_getPy(propSp)),"x"..FormatNumber(spyVoApi:getPropNum(propItem.key)),18, {anchorCcp=ccp(0, 0.5),lbType="left",lbTypeV="center"})
    end

    local lvInfo = spyInfo.lv or {0, 0, 0}
    local spyLv = lvInfo[1] or 0 -- 情报员等级
    local breakLV = lvInfo[2] or 0 -- 突破等级
    local breakTimes = lvInfo[3] or 0 -- 突破次数
    local allLvCfg, maxLv = spyVoApi:getSpyLvCfg(self.spyIdx) -- 等级配置
    local breakTimeLimit = 0 -- 突破次数上限
    local spyCfg = spyVoApi:getSpyCfg(self.spyIdx)
    local skillId = spyCfg.skill
    local cData, skillData = spyVoApi:getSkillInfo(skillId)

    for k, v in pairs(allLvCfg) do
        if v.surpassneed then
            breakTimeLimit = breakTimeLimit + 1
        end
    end

    local needBreakFlag = false -- 是否需要突破
    local btnTag
    local btnPic = "newUI_btn7.png"
    local btnStr = getlocal("upgradeBuild")
    local costInfo = nil 
    if allLvCfg[spyLv+1] and allLvCfg[spyLv+1].lvneed then
       costInfo = FormatItem(allLvCfg[spyLv+1].lvneed, nil, true) 
    end
    if spyLv ~= breakLV and allLvCfg[spyLv].surpassneed ~= nil then
        needBreakFlag = true
        btnPic = "newUI_btn8.png"
        btnStr = getlocal("breakthrough")
        costInfo = FormatItem(allLvCfg[spyLv].surpassneed, nil, true)
    end

    local nextLv, isMax
    if needBreakFlag == false then
        if spyLv < maxLv then
            nextLv = spyLv + 1
        else
            isMax = true
        end
    end

    if needBreakFlag == true then
        G_addLb(layer, ccp(G_getW(layer)/2, G_getH(layer)-20), getlocal("breakthrough"), G_getLS(20,16), {anchorCcp=ccp(0.5, 0.5), fColor=G_subTitleColor})
    else
        if isMax == true then
            local lvLb = G_addLb(layer, ccp(G_getW(layer)/2, G_getH(layer)-20), G_LV()..spyLv, 20, {anchorCcp=ccp(0.5, 0.5)})
            G_addSp(layer, ccp(G_getPx(lvLb)+G_getW(lvLb)/2+10, G_getPy(lvLb)), "eliteShip_max.png", {noTouch=true,anchorCcp=ccp(0, 0.5)})
        else
            local arrowSp = G_addSp(layer, ccp(G_getW(layer)/2, G_getH(layer)-20), "newUI_arrow5.png", {noTouch=true,anchorCcp=ccp(0.5, 0.5)})

            G_addLb(layer, ccp(G_getPx(arrowSp)-G_getW(arrowSp)/2-10, G_getPy(arrowSp)), G_LV()..spyLv, 20, {anchorCcp=ccp(1, 0.5)})

            G_addLb(layer, ccp(G_getPx(arrowSp)+G_getW(arrowSp)/2+5, G_getPy(arrowSp)), G_LV()..nextLv, 20, {anchorCcp=ccp(0, 0.5), fColor=G_ColorEquipGreen})
        end
    end

    local descBg = G_addSp(layer, ccp(G_getW(layer)*0.5, 220), "spy_train_attBg1.png", {noTouch=true,anchorCcp=ccp(0.5, 0.5),childNum=1})
    local descBgW, descBgH = G_getW(descBg), G_getH(descBg)
    local titleLb = G_addLb(descBg, ccp(descBgW/2, descBgH-20), getlocal("accessory_attChange"), G_getLS(20,16), {anchorCcp=ccp(0.5, 0.5), fColor=G_ColorGray2})

    -- 属性变化
    local attBeignY = descBgH - 40

    local curAttLbTb = {}
    local curAttInfo = spyVoApi:getSpyAttInfo(self.spyIdx)
    local curFormat = G_formatAttInfo(curAttInfo,true)
    local nextAttLbTb = {}
    local nextAttInfo = spyVoApi:getSpyAttInfo(self.spyIdx, nextLv, needBreakFlag)
    local nextFormat = G_formatAttInfo(nextAttInfo,true)

    -- 升级和突破增加的属性一样，只有两种
    for i = 1, 2, 1 do
        local str, nextStr
        if curFormat[i] then
            str = curFormat[i].nStr..curFormat[i].vStr     
        elseif nextFormat[i] then
            str = nextFormat[i].nStr.."+0"
        end
        if nextFormat[i] then
            nextStr = nextFormat[i].vStr       
        end

        local curLb = G_addLb(descBg, ccp(60+(i-1)*300, attBeignY), str, G_getLS(20, 16), {anchorCcp=ccp(0, 1), childNum=1})

        if isMax == true then
            G_addSp(descBg, ccp(G_getPx(curLb)+G_getW(curLb)+10, G_getPy(curLb)-G_getH(curLb)/2), "eliteShip_max.png", {anchorCcp=ccp(0, 0.5)})
        elseif nextStr then
            local arrowSp = G_addSp(descBg, ccp(G_getPx(curLb)+G_getW(curLb)+10, G_getPy(curLb)-G_getH(curLb)/2), "newUI_arrow5.png", {noTouch=true,anchorCcp=ccp(0, 0.5)})
            
            G_addLb(descBg, ccp(G_getPx(arrowSp)+G_getW(arrowSp)+10, G_getPy(arrowSp)), nextStr, G_getLS(20, 16), {anchorCcp=ccp(0, 0.5), childNum=1, fColor=G_ColorEquipGreen})
        end
    end

    if needBreakFlag == true then

        local curSkillLv, curSpyLvMax = spyVoApi:getSpyBreakInfo(self.spyIdx, breakTimes)
        local nextSkillLvMax, nextSpyMaxLv = spyVoApi:getSpyBreakInfo(self.spyIdx, breakTimes + 1)

        

        if curSkillLv < spyVoApi:getSkillMaxLv(skillId) then

            local skillIconSp = G_addSp(descBg, ccp(60, attBeignY-35), cData[1], {anchorCcp=ccp(0, 1), scale=0.3})

            local skillCurLv = G_addLb(descBg, ccp(G_getPx(skillIconSp)+G_getW(skillIconSp)*0.3+5, G_getPy(skillIconSp)-G_getH(skillIconSp)*0.3/2), G_LV()..curSkillLv, G_getLS(20, 16), {anchorCcp=ccp(0, 0.5), childNum=1})

            local arrowSp = G_addSp(descBg, ccp(G_getPx(skillCurLv)+G_getW(skillCurLv)+5, G_getPy(skillCurLv)), "newUI_arrow5.png", {noTouch=true,anchorCcp=ccp(0, 0.5)})
                
            G_addLb(descBg, ccp(G_getPx(arrowSp)+G_getW(arrowSp)+5, G_getPy(arrowSp)), G_LV()..nextSkillLvMax, G_getLS(20, 16), {anchorCcp=ccp(0, 0.5), childNum=1, fColor=G_ColorEquipGreen})
        end

        if spyLv < maxLv then
            local curLvLimitLb = G_addLb(descBg, ccp(360, attBeignY-35-15), getlocal("plane2_part_maxLv").." "..curSpyLvMax, G_getLS(20, 16), {anchorCcp=ccp(0, 0.5), childNum=1})

            local arrowSp2 = G_addSp(descBg, ccp(G_getPx(curLvLimitLb)+G_getW(curLvLimitLb)+5, G_getPy(curLvLimitLb)), "newUI_arrow5.png", {noTouch=true,anchorCcp=ccp(0, 0.5)})

            G_addLb(descBg, ccp(G_getPx(arrowSp2)+G_getW(arrowSp2)+5, G_getPy(arrowSp2)), nextSpyMaxLv, G_getLS(20, 16), {anchorCcp=ccp(0, 0.5), childNum=1, fColor=G_ColorEquipGreen})
        end
    end

    -- 可以升级或突破
    if isMax ~= true then
        -- 按钮 （升级||突破）
        local function btnFunc()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            self:removeInfoPanel()

            local function upCallBack()
                G_showTipsDialog(getlocal("alliance_successfulOperation"))

                if G_isNull(self.roleSp) == false then
                    G_addOneEff(self.roleSp, ccp(G_getW(self.roleSp)/2+20,G_getH(self.roleSp)/2), 10, "spy_eff_lvUp_", {blendInfo={GL_SRC_ALPHA,GL_ONE}, delay = 0.1, anchorCcp=ccp(0.5, 0.5), childNum=1, isOne=true})
                end

                self:initLvUpInfo()
                
                self:refreshPowerLb()

                self.operateFlag = true
            end
            spyVoApi:upLvSpy(self.spyIdx, upCallBack)
        end
        local btn = G_addBtn(layer, self.layerNum, ccp(self.bottomWidth/2, 50), btnStr, btnPic, btnPic, btnFunc, {anchorCcp=ccp(0.5, 0.5), childNum=2, touchNum = 5})
        -- 消耗
        local nodeW = 0
        local iw = 30

        local costNode = CCNode:create()
        costNode:setAnchorPoint(ccp(0.5,0.5))
        btn:addChild(costNode, 3)

        local function getNumCallBack(numTb)
            for k, v in pairs(numTb) do
                local costItemIcon = G_addItem(costNode, self.layerNum, ccp(nodeW, 0), iw, costInfo[k], {anchorCcp=ccp(0,0.5),touchNum=5,isNoBg=true})
                nodeW = nodeW + iw + 5
                local ownNumLb = G_addLb(costNode, ccp(nodeW, 0), costInfo[k].num, G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})
                nodeW = nodeW + G_getW(ownNumLb) + (k < #costInfo and 10 or 0)
                if v < costInfo[k].num then
                    ownNumLb:setColor(G_ColorRed)
                    btn:setEnabled(false)
                end
                costNode:setContentSize(CCSizeMake(nodeW,1))
                costNode:setPosition(ccp(G_getW(btn,true)/2, 88))
            end
        end
        G_getModuleNumByItemId(costInfo,getNumCallBack)
    end
end

-- 洗练
function spyTrainDialog:initRefineInfo()
   
    local refineInfoLayer = self:getCurBottomInfoLayer(2)

    if G_isNull(refineInfoLayer) == true then
        do return end
    end

    local layer = tolua.cast(refineInfoLayer:getChildByTag(300),"CCLayer")
    
    if layer ~= nil then
        layer:removeFromParentAndCleanup(true)
        layer = nil
    end

    layer = CCLayer:create()
    layer:setContentSize(CCSizeMake(G_getW(refineInfoLayer),G_getH(refineInfoLayer)))
    layer:setPosition(0,0)
    layer:setTag(300)
    refineInfoLayer:addChild(layer,1)

    local spyInfo = spyVoApi:getSpyInfo(self.spyIdx)

    if spyInfo == nil then
        do return end
    end

    local trialStatus, leftTrialNum, maxTrialNum = spyVoApi:getTrialStatus(self.spyIdx)

    if trialStatus ~= 4 then
        do return end
    end

    self:initWashAttInfo()

    self:initWashPropInfo()
    
    self:initRefineBtn()
end

function spyTrainDialog:initRefineBtn()
    local refineInfoLayer = self:getCurBottomInfoLayer(2)

    if G_isNull(refineInfoLayer) == true then
        do return end
    end

    local layer = tolua.cast(refineInfoLayer:getChildByTag(300),"CCLayer")

    if layer then

        local tmpMenu = tolua.cast(layer:getChildByTag(20000),"CCMenu")
        if tmpMenu then
            tmpMenu:removeFromParentAndCleanup(true)
            tmpMenu = nil
        end

        local btnStatus = spyVoApi:getRefineStatus(self.spyIdx) -- 0=初始 1=洗练中 2=自动洗练中
        if self.autoWash == true then
            btnStatus = 2
        end

        local function btnHandler(tag)
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            local function rCallBack(flag)
                G_showLoginLoading()
                self:initWashAttInfo(flag)
                self:initWashPropInfo()
                self:initRefineBtn()
                self:refreshPowerLb()
                G_cancleLoginLoading()
            end

            if tag == 1 or tag == 3 then
                if spyVoApi:checkSpyWashPropNumOk(self.washType) == false then
                    G_showTipsDialog(getlocal("noenough_prop1"))
                    do return end
                end 
                
                local function confirm()
                    spyVoApi:spyRefine(rCallBack, self.spyIdx, self.washType)
                end
                if spyVoApi:checkWashIsFull(self.spyIdx) == true then
                    G_showSureAndCancle2(self.layerNum+1,getlocal("spy_washLimit_prompt1"),confirm)
                else
                    confirm()
                end
            elseif tag == 2 then
                local function confirm()
                    self.autoWash = true
                    self:tick()
                    self:initRefineBtn()
                end
                if spyVoApi:checkWashIsFull(self.spyIdx) == true then
                    G_showSureAndCancle2(self.layerNum+1,getlocal("spy_washLimit_prompt1"),confirm)
                else
                    confirm()
                end
            elseif tag == 4 then
                spyVoApi:spyRefineSave(rCallBack, self.spyIdx)
            elseif tag == 5 then
                G_showLoginLoading(3)
                self.autoWash = nil
                self:initRefineBtn()
            end
        end

        local btnStr1, btnPic1, btnTag1
        local btnStr2, btnPic2, btnTag2
        local touchNum = 5
        local btnPosX = 375
        if btnStatus == 0 then -- 初始
            btnStr1 = getlocal("spy_train_wash1")
            btnStr2 = getlocal("spy_train_wash2")
            btnPic1 = "newUI_btn5.png"
            btnPic2 = "newUI_btn4.png"
            btnTag1 = 1
            btnTag2 = 2
        elseif btnStatus == 1 then -- 洗练中
            btnStr1 = getlocal("spy_train_wash3")
            btnStr2 = getlocal("spy_train_wash4")
            btnPic1 = "newUI_btn5.png"
            btnPic2 = "newUI_btn4.png"
            btnTag1 = 3
            btnTag2 = 4
        elseif btnStatus == 2 then -- 自动洗练中
            btnStr1 = getlocal("spy_train_wash5")
            btnPic1 = "newUI_btn5.png"
            btnTag1 = 5
            touchNum = 9
            btnPosX = 455
        end
        
        local btnItem, btnMenu = G_addBtn(layer, self.layerNum, ccp(0,0), btnStr1, btnPic1, btnPic1, btnHandler, {anchorCcp=ccp(0.5, 0.5), childNum=2, touchNum = touchNum, fsize=G_getLS(20,16)})
        btnItem:setPosition(btnPosX, 50)
        btnItem:setTag(btnTag1)
        btnMenu:setTag(20000)

        if btnStatus ~= 2 then
            local btnItem2 = GetButtonItem6(btnPic2,btnHandler,btnStr2,G_getLS(20,16))
            btnItem2:setPosition(540, G_getPy(btnItem))
            btnMenu:addChild(btnItem2)
            btnItem2:setTag(btnTag2)
        end
    end
end

function spyTrainDialog:initWashAttInfo(saveFlag)

    local refineInfoLayer = self:getCurBottomInfoLayer(2)

    if G_isNull(refineInfoLayer) == true then
        do return end
    end

    local layer = tolua.cast(refineInfoLayer:getChildByTag(300),"CCLayer")
    
    if layer == nil then
        do return end
    end

    local spyInfo = spyVoApi:getSpyInfo(self.spyIdx)

    if spyInfo == nil then
        do return end
    end

    local trialStatus, leftTrialNum, maxTrialNum = spyVoApi:getTrialStatus(self.spyIdx)

    if trialStatus ~= 4 then
        do return end
    end

    local propNumLayer = tolua.cast(layer:getChildByTag(10001),"CCLayer")
    if propNumLayer then
        propNumLayer:removeFromParentAndCleanup(true)
        propNumLayer = nil
    end

    propNumLayer = CCLayer:create()
    propNumLayer:setContentSize(CCSizeMake(G_getW(layer),G_getH(layer)))
    propNumLayer:setPosition(0,0)
    propNumLayer:setTag(10001)
    layer:addChild(propNumLayer,1)

    if spyVoApi:checkWashIsFull(self.spyIdx) == true and spyVoApi:checkSpyLvIsMax(self.spyIdx) == false then
        local needLv = spyVoApi:getWashLimitNeedLv(self.spyIdx)
        if needLv then
            G_addWrapLb(propNumLayer,ccp(G_getW(propNumLayer)/2, G_getH(propNumLayer)+60),getlocal("spy_washLimit_prompt",{needLv}),G_getLS(20,16),G_SW-30, {anchorCcp=ccp(0.5, 0),lbType="center",lbTypeV="bottom"})
        end
    end

    local washCfg = spyVoApi:getCfg("propwash")
    local posXTb = G_getIconSequencePosx(2,100,G_SW/2-20,#washCfg)
    for k, v in pairs(washCfg) do
        local propItem = FormatItem(v.needprop, nil, true)[1]
        local propSp = G_addItem(propNumLayer, self.layerNum, ccp(posXTb[k],G_SH-95), 40, propItem, {anchorCcp=ccp(0.5,0.5), touchNum=5, childNum=1, isNoBg=true})
        G_addLb(propNumLayer,ccp(G_getPx(propSp)+22, G_getPy(propSp)),"x"..FormatNumber(spyVoApi:getPropNum(propItem.key)),18, {anchorCcp=ccp(0, 0.5),lbType="left",lbTypeV="center"})
    end

    local attBg = tolua.cast(layer:getChildByTag(10000),"CCSprite")
    if attBg then
        attBg:removeFromParentAndCleanup(true)
        attBg = nil
    end

    attBg = G_addSp(layer, ccp(G_getW(layer)*0.5, 110), "spy_train_attBg2.png", {noTouch=true,anchorCcp=ccp(0.5, 0),childNum=1, tag=10000})

    local attData = spyVoApi:getRefineAttInfo(self.spyIdx)
    local curAttInfo = G_formatAttInfo(attData.cur,true,true)
    local diffAttInfo = G_formatAttInfo(attData.diff,true)
    local maxAttInfo = G_formatAttInfo(attData.max,true,true)
    local cellHeight = 38
    for k, v in pairs(curAttInfo) do
        
        local colorQuality, attQuality = spyVoApi:getRefineAttQuality(self.spyIdx,v.key)
        local posY = G_getH(attBg)-(k-1)*cellHeight - cellHeight/2
        if colorQuality > 0 then
            G_addSp(attBg, ccp(G_getW(attBg)*0.5, G_getH(attBg)-(k-1)*cellHeight), "spy_train_attCell"..(colorQuality)..".png", {noTouch=true,anchorCcp=ccp(0.5, 1),childNum=1})
        end
        
        local nameLb = G_addWrapLb(attBg,ccp(95, posY),v.nStr,G_getLS(20,15),110, {anchorCcp=ccp(1, 0.5),lbType=G_getLS("center","right"),lbTypeV="center"})
        nameLb:setColor(G_AccessoryColorTb[(colorQuality)] or G_ColorWhite)

        -- 数值增加了，播放特效
        if saveFlag == true and self.lastCurAttInfo and self.lastCurAttInfo[k] and self.lastCurAttInfo[k].value and curAttInfo[k].value and self.lastCurAttInfo[k].value < curAttInfo[k].value then
            G_addOneEff(attBg, ccp(G_getW(attBg)*0.5, G_getH(attBg)-(k-1)*cellHeight-19), 8, "spy_eff_att2_", {blendInfo={GL_SRC_ALPHA,GL_ONE}, delay = 0.1, anchorCcp=ccp(0.5, 0.5), childNum=100, isOne=true})
        end

        local barPosX = G_getLS(90,100)+137
        -- 123蓝绿红 三种进度条
        for i = 1, 3, 1 do
            local sp = CCSprite:createWithSpriteFrameName("spy_train_bar"..(i-1)..".png")
            local proBar = CCProgressTimer:create(sp)
            proBar:setMidpoint(ccp(0,1))
            proBar:setBarChangeRate(ccp(1, 0))
            proBar:setType(kCCProgressTimerTypeBar)
            proBar:setTag(i)
            proBar:setPosition(barPosX,posY)
            attBg:addChild(proBar,5-i)

            if curAttInfo[k].value > 0 then
                proBar:setPercentage(curAttInfo[k].value/maxAttInfo[k].value*100)
            else
                proBar:setPercentage(0)
            end

            if diffAttInfo and diffAttInfo[k] then
                if diffAttInfo[k].value > 0 then -- 增加
                    if i == 2 then
                        proBar:setPercentage((curAttInfo[k].value+diffAttInfo[k].value)/maxAttInfo[k].value*100)
                    elseif i == 3 then
                        proBar:setVisible(false)
                    end
                elseif diffAttInfo[k].value < 0 then -- 减少
                    if i == 1 then
                        proBar:setPercentage((curAttInfo[k].value+diffAttInfo[k].value)/maxAttInfo[k].value*100)
                    elseif i == 2 then
                        proBar:setVisible(false)
                    elseif i == 3 then
                        proBar:setPercentage(curAttInfo[k].value/maxAttInfo[k].value*100)
                    end
                else
                    if i ~= 1 then
                        proBar:setVisible(false)
                    end
                end
            else
                if i ~= 1 then
                    proBar:setVisible(false)
                end
            end
        end

        G_addSp(attBg, ccp(barPosX, posY), "spy_train_barBg.png", {noTouch=true,anchorCcp=ccp(0.5, 0.5),childNum=1})

        local valueStr = v.vStr.."/"..maxAttInfo[k].vStr
        local valueLb = G_addLb(attBg,ccp(420, posY),valueStr,G_getLS(18,16), {anchorCcp=ccp(0, 0.5),lbType="left",lbTypeV="center"})

        if diffAttInfo and diffAttInfo[k] then
            valueLb:setPositionX(390)
            local vDiffLb = G_addLb(attBg,ccp(G_getPx(valueLb)+130, posY),diffAttInfo[k].vStr,G_getLS(18,16), {anchorCcp=ccp(0, 0.5),lbType="left",lbTypeV="center"})
            if diffAttInfo[k].value > 0 then
                vDiffLb:setColor(G_ColorEquipGreen)
            elseif diffAttInfo[k].value < 0 then
                vDiffLb:setColor(G_ColorRedFlower)
            end
        end
    end

    self.lastCurAttInfo = curAttInfo
end

function spyTrainDialog:initWashPropInfo()

    local refineInfoLayer = self:getCurBottomInfoLayer(2)

    if G_isNull(refineInfoLayer) == true then
        do return end
    end

    local layer = tolua.cast(refineInfoLayer:getChildByTag(300),"CCLayer")
    
    if layer == nil then
        do return end
    end

    local propNumLayer = tolua.cast(layer:getChildByTag(10002),"CCLayer")
    if propNumLayer then
        propNumLayer:removeFromParentAndCleanup(true)
        propNumLayer = nil
    end

    propNumLayer = CCLayer:create()
    propNumLayer:setContentSize(CCSizeMake(G_getW(layer),G_getH(layer)))
    propNumLayer:setPosition(0,0)
    propNumLayer:setTag(10002)
    layer:addChild(propNumLayer,1)

    local spyInfo = spyVoApi:getSpyInfo(self.spyIdx)

    if spyInfo == nil then
        do return end
    end

    local trialStatus, leftTrialNum, maxTrialNum = spyVoApi:getTrialStatus(self.spyIdx)

    if trialStatus ~= 4 then
        do return end
    end

    local function clickHandler(tag)
        local idx = tag - 200
        local borderSp = tolua.cast(propNumLayer:getChildByTag(100+idx),"CCSprite")
        if borderSp then
            if borderSp:isVisible() == true then
                return true
            else
                local preBorderSp = tolua.cast(propNumLayer:getChildByTag(100+self.washType),"CCSprite")
                if preBorderSp then
                    preBorderSp:setVisible(false)
                end
                self.washType = idx
                borderSp:setVisible(true)
            end
        end
        return false
    end

    local washCfg = spyVoApi:getCfg("propwash")
    for k, v in pairs(washCfg) do
        local borderSp = G_addSp(propNumLayer, ccp(135+(k-1)*100, 50), "spy_train_border.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5),childNum=3, tag=100+k})
        borderSp:setVisible(k == self.washType)

        local propItem = FormatItem(v.needprop, nil, true)[1]
        local propSp, _, numLb = G_addItem(propNumLayer, self.layerNum, ccp(G_getPx(borderSp),G_getPy(borderSp)), 70, propItem, {callFun=clickHandler,anchorCcp=ccp(0.5,0.5),touchNum=5, childNum=1, tag=200+k, isShowNum=true, numSize=18})
        if spyVoApi:getPropNum(propItem.key) < propItem.num then
            numLb:setColor(G_ColorRedFlower)
        end
    end
end

function spyTrainDialog:toLeftPage()
    local tmpIdx = self.pageIdx - 1
    if tmpIdx < 1 then
        tmpIdx = self.maxSpyNum
    end
    local spyIdx = self.spyList[tmpIdx]
    if spyIdx then
        self.spyIdx = spyIdx
        self.pageIdx = tmpIdx
        self:switchPageLayer()
    end
end

function spyTrainDialog:toRightPage()
    local tmpIdx = self.pageIdx + 1
    if tmpIdx > self.maxSpyNum then
        tmpIdx = 1
    end
    local spyIdx = self.spyList[tmpIdx]
    if spyIdx then
        self.spyIdx = spyIdx
        self.pageIdx = tmpIdx
        self:switchPageLayer()
    end
end

function spyTrainDialog:switchPageLayer()
    if self.pageList[self.pageIdx] == nil then
        local layer = CCLayer:create()
        layer:setContentSize(CCSizeMake(G_SW, G_SH))
        layer:setPosition(-9999,-9999)
        layer:setVisible(false)
        self.bgLayer:addChild(layer, 1)
        self.pageList[self.pageIdx] = layer

        self:refreshShowInfo()
    end

    for k, v in pairs(self.pageList) do
        if k == self.pageIdx then
            v:setVisible(true)
            v:setPosition(0,0)
        else
            v:setVisible(false)
            v:setPosition(-9999,-9999)
        end
    end
end

function spyTrainDialog:getTabIdx()
    if self.tabIdx[self.pageIdx] == nil then
        self.tabIdx[self.pageIdx] = 1
    end
    return self.tabIdx[self.pageIdx]
end

function spyTrainDialog:setTabIdx(idx)
    self.tabIdx[self.pageIdx] = idx
end

function spyTrainDialog:getCurBottomInfoLayer(tabIdx)
    local pageLayer = self.pageList[self.pageIdx]
    if G_isNull(pageLayer) == true then
        do return end
    end

    local tabLayer = tolua.cast(pageLayer:getChildByTag(102),"CCLayer")
    if tabLayer == nil then
        do return end
    end

    local layer = tolua.cast(tabLayer:getChildByTag(200+(tabIdx or self:getTabIdx())),"CCLayer")
    return layer
end

function spyTrainDialog:refreshPowerLb()

    if self.pageList == nil then
        do return end
    end

    local pageLayer = self.pageList[self.pageIdx]
    if G_isNull(pageLayer) == true then
        do return end
    end

    local roleLayer = tolua.cast(pageLayer:getChildByTag(101),"CCLayer")
    if roleLayer == nil then
        do return end
    end

    local powerLb = tolua.cast(roleLayer:getChildByTag(789),"CCLabelTTF")

    if G_isNull(powerLb) == false then
        local curPower = spyVoApi:getSpyStrength(self.spyIdx)
        powerLb:setString(getlocal("warAirShip_streng_qd",{curPower}))
        local diffLb = tolua.cast(powerLb:getChildByTag(10001),"CCLabelTTF")
        if self:getTabIdx() == 2 then
            if spyVoApi:getRefineStatus(self.spyIdx) == 1 then
                local unSavePower = spyVoApi:getSpyStrength(self.spyIdx, true)
                local diff = unSavePower - curPower
                local diffStr = diff >= 0 and "+"..diff or diff
                local diffColor = diff >= 0 and G_ColorEquipGreen or G_ColorRedFlower 
                if diffLb == nil then
                    G_addLb(powerLb,ccp(G_getW(powerLb)+20, G_getH(powerLb)/2), diffStr, G_getLS(22,18), {anchorCcp=ccp(0, 0.5), fColor=diffColor, boldFlag=true, tag=10001})
                else
                    diffLb:setString(diffStr) 
                    diffLb:setColor(diffColor)
                end
            else
                if diffLb ~= nil then
                    diffLb:removeFromParentAndCleanup(true)
                    diffLb = nil
                end
            end
        else
            if diffLb ~= nil then
                diffLb:removeFromParentAndCleanup(true)
                diffLb = nil
            end
        end
    end
end

function spyTrainDialog:tick()
    if self:checkCanRefresh() == false then
        do return end
    end

    -- 如果没开启自动洗练,直接return
    if self.autoWash ~= true then
        if G_isNull(self.autoWashForbidLayer) == false then
            self.autoWashForbidLayer:removeFromParentAndCleanup(true)
            self.autoWashForbidLayer = nil
        end
        G_cancleLoginLoading()
        do return end
    end

    local function exitAutoWashHandler(flag)
        self.autoWash = nil
        G_showTipsDialog(getlocal("spy_autoWash_prompt"..flag))
        if G_isNull(self.autoWashForbidLayer) == false then
            self.autoWashForbidLayer:removeFromParentAndCleanup(true)
            self.autoWashForbidLayer = nil
        end
        G_showLoginLoading()
        self:initRefineInfo()
        G_cancleLoginLoading()
    end

    -- 判断是否还有道具
    if spyVoApi:checkSpyWashPropNumOk(self.washType) == false then
        exitAutoWashHandler(1)
        do return end
    end 

    -- 判断所有属性是否都满了
    if spyVoApi:checkWashIsFull(self.spyIdx) == true then
        exitAutoWashHandler(2)
        do return end
    end

    if G_isNull(self.autoWashForbidLayer) == true then
        self.autoWashForbidLayer = CCLayer:create()
        self.autoWashForbidLayer:setContentSize(CCSizeMake(G_SW, G_SH))
        self.autoWashForbidLayer:setPosition(0,0)
        self.bgLayer:addChild(self.autoWashForbidLayer)

        local panelBg = G_addScale9Sp(self.autoWashForbidLayer, ccp(0, 0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0, 0), childNum=1, layerNum=self.layerNum, touchNum=8, callFun=function()end})
        panelBg:setVisible(false)
    end

    if self.autoWashRequest == true then
        do return end
    end

    local function rCallBack()
        self:initWashAttInfo()
        self:initWashPropInfo()
        self:refreshPowerLb()
        self.autoWashRequest = nil
    end
    self.autoWashRequest = true
    spyVoApi:spyRefineAuto(rCallBack, self.spyIdx, self.washType)

end