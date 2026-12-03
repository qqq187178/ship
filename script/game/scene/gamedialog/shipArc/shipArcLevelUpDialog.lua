-- 舰队档案升级界面
shipArcLevelUpDialog=commonDialog:new()

function shipArcLevelUpDialog:new(selectDocIdx, closeCallBack)
    local nc={}
    nc.selectDocIdx = selectDocIdx -- 当前选择升级的档案
    nc.selectMedal = nil -- 选中的徽章
    nc.closeCallBack = closeCallBack

    setmetatable(nc,self)
    self.__index=self


    return nc
end

function shipArcLevelUpDialog:dispose()
    if self.closeCallBack then
        self.closeCallBack()
    end
    G_rj("public/shipArc/shipArc_detailBg.jpg")
    G_rj("public/shipArc/shipArc_detailBg2.png")
    
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    self = nil
end

function shipArcLevelUpDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    -- 背景
    G_addSp_noPlist(self.bgLayer, "public/shipArc/shipArc_detailBg.jpg", ccp(G_SW*0.5, G_SH-80), {anchorCcp=ccp(0.5, 1), childNum=0})

    self.maxDocIdx = #shipArcVoApi:getConfig("taskList")

    -- 档案主体
    self:addMainContent()
    -- 属性展示、升级消耗
    self:refreshAttContent()
    -- 等级预览弹板
    local function showLvSD()
        PlayEffect(audioCfg.mouseClick)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end

        shipArcVoApi:showArcLvSD(self.layerNum+1, self.selectDocIdx)
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW-40, G_SH-116), "", "shipArc_lvPre.png", "shipArc_lvPre.png", showLvSD, {anchorCcp=ccp(0.5, 0.5),childNum=6,touchNum=5})

    -- 左右切换按钮
    local btnY = G_SH - 315
    local function turnType(a, b, tag)
        PlayEffect(audioCfg.mouseClick)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end

        if tag == 11 then -- 左滑
            if self.selectDocIdx == 1 then
                self.selectDocIdx = self.maxDocIdx
            else
                self.selectDocIdx = self.selectDocIdx - 1
            end
        elseif tag  == 12 then -- 右滑
            if self.selectDocIdx == self.maxDocIdx then
                self.selectDocIdx = 1
            else
                self.selectDocIdx = self.selectDocIdx + 1
            end
        end

        self.selectMedal = nil
        self:refreshUI()
    end
    local leftBtn = G_addSp(self.bgLayer, ccp(15, btnY), "shipArc_arrow.png", {anchorCcp=ccp(0.5, 0.5), layerNum=self.layerNum, childNum=6,touchNum=5,tag=11, callFun=turnType, flipX=true})
    local rightBtn = G_addSp(self.bgLayer, ccp(G_SW-15, btnY), "shipArc_arrow.png", {anchorCcp=ccp(0.5, 0.5), layerNum=self.layerNum,childNum=6,touchNum=5,tag=12, callFun=turnType})
end

function shipArcLevelUpDialog:addMainContent(addEff)
    if self.docNode and G_isNull(self.docNode) == false then
        self.docNode:removeFromParentAndCleanup(true)
        self.docNode = nil
    end

    local docNode = CCNode:create()
    docNode:setAnchorPoint(ccp(0.5,0.5))
    docNode:setPosition(ccp(G_SW/2, G_SH - 324))
    docNode:setContentSize(CCSizeMake(G_SW, 1))
    self.bgLayer:addChild(docNode, 2)

    local docBg = G_addSp_noPlist(docNode, "public/shipArc/shipArc_detailBg2.png", ccp(G_SW*0.5, 0), {anchorCcp=ccp(0.5, 0.5), childNum=0})
    local medalPosTb = {ccp(408, G_getH(docBg)-116), ccp(341, G_getH(docBg)-222), ccp(477, G_getH(docBg)-222)}
    -- 档案等级配置
    local allDocLvCfg = shipArcVoApi:getDocCfg(self.selectDocIdx)

    local docInfo = shipArcVoApi:getEachArcData(self.selectDocIdx)
    local docLv = docInfo[1] or 0 -- 档案等级
    local medalInfo = docInfo[2] or {0, 0, 0} -- 勋章等级
    local shipType = allDocLvCfg[1].shiptype -- 生效船类型
    
    local showQuality = docLv > 0 and allDocLvCfg[docLv].quality or 0 -- 品质
    local starNum = docLv > 0 and allDocLvCfg[docLv].star or 0  -- 星级
    local medalSelectSpTb = {}
    local selectDocSp
    
    -- 档案
    local function refreshInfo()
        PlayEffect(audioCfg.mouseClick)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end

        self.selectMedal = nil
        selectDocSp:setVisible(true)
        for i = 1, 3, 1 do
            medalSelectSpTb[i]:setVisible(false)
        end
        self:refreshAttContent() -- 属性切换
    end
    local bgSp = G_addSp(docBg, ccp(163, G_getH(docBg)/2+20), "shipArc_doc"..showQuality..".png", {anchorCcp=ccp(0.5, 0.5), layerNum=self.layerNum, touchNum=3, callFun=refreshInfo})
    -- 选中框
    selectDocSp = G_addSp(bgSp, getCenterPoint(bgSp), "shipArc_docSelect.png", {anchorCcp=ccp(0.5, 0.5), noTouch=true})
    selectDocSp:setVisible(self.selectMedal == nil)
    -- 勋章
    local medalY = bgSp:getPositionY() -70
    local spW = 106
    local spInterval = 7

    local function medalTouch(a, b, tag)
        PlayEffect(audioCfg.mouseClick)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end

        self.selectMedal = tag
        for i = 1, 3, 1 do
            medalSelectSpTb[i]:setVisible(self.selectMedal == i)
        end
        selectDocSp:setVisible(false)

        self:refreshAttContent() -- 属性切换
    end
    for i = 1, 3, 1 do
        local medalPic, bgPic = shipArcVoApi:getMedalPic(self.selectDocIdx, i)
        local mBg = G_addSp(docBg, medalPosTb[i], bgPic, {anchorCcp=ccp(0.5, 0.5), childNum=3, layerNum=self.layerNum, callFun=medalTouch, touchNum=4, tag=i})
        G_addSp(mBg, getCenterPoint(mBg), medalPic, {anchorCcp=ccp(0.5, 0.5), childNum=3})

        local selectSp = G_addSp(mBg, getCenterPoint(mBg), "shipArc_medalSelect.png", {anchorCcp=ccp(0.5, 0.5), childNum=4})
        selectSp:setVisible(self.selectMedal == i)
        medalSelectSpTb[i] = selectSp

        if addEff == true and self.selectMedal and self.selectMedal == i then
            G_addOneEff(docBg, ccp(medalPosTb[i].x, medalPosTb[i].y + 40), 9, "shipArc_upLevelEff_", {delay = 0.1, scale=0.55, childNum=10, startIdx = 0,blendInfo={GL_SRC_ALPHA, GL_ONE},isOne=true})
        end
    end
    -- 星级
    if docLv > 0 then
        local starY = G_getH(bgSp)-215
        local spW2 = 24
        local spInterval2 = 6
        local beginPosX2 = (G_getW(bgSp) - (spW2+spInterval)*starNum + spInterval)/2 + spW2/2 - 10
        for i = 1, starNum, 1 do
            local starSp = G_addSp(bgSp, ccp(beginPosX2+(i-1)*(spW2+spInterval2), starY), "shipArc_star.png", {anchorCcp=ccp(0.5, 0.5), scale=0.6})
            if i == starNum and addEff == true and self.selectMedal == nil then -- 星星特效
                starSp:setOpacity(0)
                local effSp = G_addSp(bgSp,ccp(G_getW(bgSp)/2-10, 0),"shipArc_upLevelEff_0.png",{anchorCcp=ccp(0.5,0),noTouch=true,childNum=5})
                local seq1 = G_getImageSequenceAnimate("shipArc_upLevelEff_",0,4,0.1)
                local seq2 = G_getImageSequenceAnimate("shipArc_upLevelEff_",5,9,0.1)
                local function showStarEff()
                    G_addOneEff(starSp, getCenterPoint(starSp), 9, "shipArc_starEff_", {delay = 0.1, scale=1, childNum=1, startIdx = 0,blendInfo={GL_SRC_ALPHA, GL_ONE},isOne=true})
                end
                local function removeEff()
                    if effSp then
                        effSp:removeFromParentAndCleanup(true)
                        effSp = nil
                    end
                    starSp:setOpacity(255)
                end
                effSp:runAction(G_getActionSequence({seq1, CCCallFunc:create(showStarEff),seq2,CCCallFunc:create(removeEff)}))
            end
        end
    end
    -- 名字
    local docName = getlocal("ac_hllx_ship_name"..shipType)
    local docNameLb = G_addWrapLb(bgSp, ccp(G_getW(bgSp)/2-10, 58), docName, G_getLS(18,16), G_getW(bgSp)-20, {anchorCcp=ccp(0.5, 0.5), childNum=2,lbType="center", fColor = ccc3(255, 255, 255)})
    -- 船图标
    local shipPic = "shipArc_ship1_"..shipType..".png"
    G_addSp(bgSp, ccp(G_getW(bgSp)/2, G_getH(bgSp)-155), shipPic, {anchorCcp=ccp(0.5, 0.5)})

    if addEff == true and self.oldQuality and self.oldQuality ~= showQuality then
        G_addOneEff(bgSp,ccp(G_getW(bgSp)/2-10, -45), 7, "shipArc_qualityChangeEff_", {anchorCcp=ccp(0.5,0), delay = 0.1, scale=1, childNum=5, startIdx = 0,blendInfo={GL_SRC_ALPHA, GL_ONE},isOne=true})
        self.oldQuality = showQuality
    end

    self.docNode = docNode
end

function shipArcLevelUpDialog:refreshAttContent()
    if self.attNode and G_isNull(self.attNode) == false then
        self.attNode:removeFromParentAndCleanup(true)
        self.attNode = nil
    end

    local attNode = CCNode:create()
    attNode:setAnchorPoint(ccp(0.5,0.5))
    attNode:setPosition(ccp(G_SW/2, G_SH - 608))
    attNode:setContentSize(CCSizeMake(G_SW, 1))
    self.bgLayer:addChild(attNode, 2)

    local allDocLvCfg = shipArcVoApi:getDocCfg(self.selectDocIdx)
    local docInfo = shipArcVoApi:getEachArcData(self.selectDocIdx)
    local docLv = docInfo[1] or 0 -- 档案等级
    local medalInfo = docInfo[2] or {0, 0, 0} -- 勋章等级
    local maxDocLv = #allDocLvCfg

    local isMedalAtt = false
    if self.selectMedal ~= nil then
        isMedalAtt = true
    end

    local titleStr = getlocal("shipArc_lb_att1")
    local curAttTb = {}
    local nextAttTb = {}
    local reachMax = false

    if isMedalAtt == true then
        titleStr = getlocal("shipArc_lb_att2")
        local medalLv = medalInfo[self.selectMedal] or 0
        local allMedalCfg = shipArcVoApi:getMedalCfg(self.selectDocIdx, self.selectMedal)
        local maxMedalLv = #allMedalCfg
        if medalLv <= 0 then
            nextAttTb = allMedalCfg[medalLv+1].attr
        elseif medalLv >= maxMedalLv then
            reachMax = true
            curAttTb = allMedalCfg[maxMedalLv].attr
        else
            curAttTb = allMedalCfg[medalLv].attr
            nextAttTb = allMedalCfg[medalLv+1].attr
        end
    else
        if docLv <= 0 then
            nextAttTb = allDocLvCfg[docLv+1].attr
        elseif docLv >= maxDocLv then
            reachMax = true
            curAttTb = allDocLvCfg[maxDocLv].attr
        else
            curAttTb = allDocLvCfg[docLv].attr
            nextAttTb = allDocLvCfg[docLv+1].attr
        end
    end

    local titleBg = G_addSp(attNode, ccp(G_SW/2, 0), "shipArc_attTitleBg.png", {anchorCcp=ccp(0.5, 1)})
    G_addLb(titleBg, getCenterPoint(titleBg), titleStr, G_getLS(20, 18), {anchorCcp=ccp(0.5,0.5), fColor=G_subTitleColor})

    local centerY = titleBg:getPositionY() - 65
    if reachMax == true then
        -- 当前属性
        local attInfo = armyUniformTechVoApi:formatCurAtt(curAttTb)
        for k, v in pairs(attInfo) do
            local nLb = G_addLb(attNode, ccp(G_SW/2-5, centerY), v.nStr, 16, {anchorCcp=ccp(1, 0.5), childNum=1, fColor=ccc3(211, 211, 211)})
            local vLb = G_addLb(attNode, ccp(G_SW/2, nLb:getPositionY()), v.vStr, 18, {anchorCcp=ccp(0, 0.5), childNum=1, fColor=G_ColorGreenNew})

        end
    else
        local curAttInfo = armyUniformTechVoApi:formatCurAtt(curAttTb)
        local nextAttInfo = armyUniformTechVoApi:formatCurAtt(nextAttTb)

        -- 箭头
        local arrSp = G_addSp(attNode, ccp(G_SW/2, centerY), "newUI_arrow2.png", {anchorCcp=ccp(0.5, 0.5), scale=0.8})
        if #curAttInfo <= 0 then
            local attKey
            for k, v in pairs(nextAttTb) do
                attKey = k
            end
            local temp = {}
            temp[attKey] = 0
            local tempFormat = armyUniformTechVoApi:formatCurAtt(temp)

            local nLb = G_addLb(attNode, ccp(G_SW/2-200, centerY), tempFormat[1].nStr, 16, {anchorCcp=ccp(1, 0.5), childNum=1, fColor=ccc3(211, 211, 211)})
            local vLb = G_addLb(attNode, ccp(G_SW/2-195, nLb:getPositionY()), tempFormat[1].vStr, 18, {anchorCcp=ccp(0, 0.5), childNum=1, fColor=G_ColorGreenNew})
            -- G_addLb(attNode, ccp(G_SW/2 - 200, centerY), getlocal("alliance_info_content"), G_getLS(20, 18), {anchorCcp=ccp(0.5,0.5)})
        else
            -- 当前属性
            for k, v in pairs(curAttInfo) do
                local nLb = G_addLb(attNode, ccp(G_SW/2-200, centerY), v.nStr, 16, {anchorCcp=ccp(1, 0.5), childNum=1, fColor=ccc3(211, 211, 211)})
                local vLb = G_addLb(attNode, ccp(G_SW/2-195, nLb:getPositionY()), v.vStr, 18, {anchorCcp=ccp(0, 0.5), childNum=1, fColor=G_ColorGreenNew})
            end

        end
        -- 下一级属性
        for k, v in pairs(nextAttInfo) do
            local nLb = G_addLb(attNode, ccp(G_SW/2+200, centerY), v.nStr, 16, {anchorCcp=ccp(1, 0.5), childNum=1, fColor=ccc3(211, 211, 211)})
            local vLb = G_addLb(attNode, ccp(G_SW/2+205, nLb:getPositionY()), v.vStr, 18, {anchorCcp=ccp(0, 0.5), childNum=1, fColor=G_ColorGreenNew})
        end
    end

    -- 升级消耗
    if reachMax == true then
        G_addLb(attNode, ccp(G_SW/2, titleBg:getPositionY() - 200), getlocal("infoStation_mInfo_max"), G_getLS(20, 18), {anchorCcp=ccp(0.5,0.5)})
    else
        local titleBg2 = G_addSp(attNode, ccp(G_SW/2, titleBg:getPositionY()-110), "shipArc_attTitleBg.png", {anchorCcp=ccp(0.5, 1)})
        G_addLb(titleBg2, getCenterPoint(titleBg2), getlocal("heroUpgradeCost"), G_getLS(20, 18), {anchorCcp=ccp(0.5,0.5), fColor=G_subTitleColor})
        
        local canUp = true
        local propEnough = true
        local upCost = shipArcVoApi:getDocUpCost(self.selectDocIdx)
        if isMedalAtt == true then
            if docLv <= 0 then
                canUp = false
            end
            upCost = shipArcVoApi:getMedalUpCost(self.selectDocIdx, self.selectMedal)
        end

        -- 升级消耗
        local nodeW = 0
        local costNode = CCNode:create()
        costNode:setAnchorPoint(ccp(0.5,0.5))
        costNode:setPosition(ccp(G_SW/2, titleBg2:getPositionY()-75))

        if upCost then
            local iconW = 70
            for k, v in pairs(upCost) do
                -- 图标
                local icon = G_addItem(costNode, self.layerNum, ccp(nodeW, 0), iconW, v, {anchorCcp=ccp(0,0.5), touchNum=3})
                -- 道具数量
                local ownNum = shipArcVoApi:getPropNum(v.key)
                local needNum = v.num
                local ownStr = getlocal("ac_redbagback_lb3", {FormatNumber(ownNum), needNum})
                local ownNumLb = G_addLb(icon, ccp(G_getW(icon)/2, -20), ownStr, G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=1, scale=1/0.7})
                if ownNum < needNum then
                    propEnough = false
                    ownNumLb:setColor(G_ColorRed)
                end

                nodeW = nodeW + iconW
                if k ~= #upCost then
                    nodeW = nodeW + 50
                end
            end
        end

        costNode:setContentSize(CCSizeMake(nodeW, 1))
        attNode:addChild(costNode, 3)

        -- 升级按钮
        local function upFunc()
            PlayEffect(audioCfg.mouseClick)
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end

            local allDocLvCfg = shipArcVoApi:getDocCfg(self.selectDocIdx)
            local docInfo = shipArcVoApi:getEachArcData(self.selectDocIdx)
            local docLv = docInfo[1] or 0 -- 档案等级            
            self.oldQuality = docLv > 0 and allDocLvCfg[docLv].quality or 0 -- 品质

            if propEnough == false then
                G_showTipsDialog(getlocal("notenoughprop"))
                do return end
            end

            local function upgradeCallBack()
                if G_checkCanRrefreshAfterRequest(self) == true then
                    local function effEndFunc()
                        self:refreshUI(true)
                    end
                    effEndFunc()
                end
            end
            if isMedalAtt == true then
                shipArcVoApi:upMedal(upgradeCallBack, self.selectDocIdx, self.selectMedal)
            else
                shipArcVoApi:upArc(upgradeCallBack, self.selectDocIdx)
            end
        end
        local btnUp = G_addBtn(costNode, self.layerNum, ccp(nodeW/2, -115), getlocal("upgradeBuild"), "newUI_btn5.png", "newUI_btn5.png", upFunc, {anchorCcp=ccp(0.5,0.5)})
        btnUp:setEnabled(canUp)
        if canUp == false and self.selectMedal then
            G_addWrapLb(btnUp, ccp(G_getW(btnUp)/2, G_getH(btnUp) + 5), getlocal("shipArc_lb_levelUpTips"), G_getLS(20,18), G_SW - 20 , {anchorCcp=ccp(0.5, 0), lbType="center", fColor=G_ColorRed})
        end
    end

    self.attNode = attNode
end

function shipArcLevelUpDialog:refreshUI(addEff)
    self:addMainContent(addEff)
    self:refreshAttContent()
end