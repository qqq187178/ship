
-- 战地孤岛 建筑详情小界面 (dType: 1=详情 2=升级)
warLandBuildDetailSD=newSmallDialog:new()

function warLandBuildDetailSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.infoSelectIdx = 1 -- 详情界面 1=当前建筑 2=满级建筑
    nc.upFlag = false

    G_ap("public/warLand/warLandBuildDetailImage")
    G_ap("public/relic/relicImage3")
    return nc
end

function warLandBuildDetailSD:initOtherParams(params)
    if params.dType then
        self.dType = params.dType
    end
    if params.buildKey then
        self.buildKey = params.buildKey
        if self.dType == 1 then
            self.buildKeyTb = {self.buildKey, warLandVoApi:getBuildMaxKey(self.buildKey)}
        end
    end
    if params.gridKey then
        self.gridKey = params.gridKey
    end
    if params.tabType then
        self.tabType = params.tabType -- 仓库页签
    end
end

function warLandBuildDetailSD:disposeOther()
    G_rp("public/warLand/warLandBuildDetailImage")
    G_rp("public/relic/relicImage3")
    G_rj("public/warLand/warLand_banner_1.jpg")
end

function warLandBuildDetailSD:initContent()

    self.bgSp = G_addSp_noPlist(self.bgLayer, "public/warLand/warLand_banner_1.jpg", ccp(self.dialogWidth/2,self.dialogHeight-50), {noTouch=true,anchorCcp=ccp(0.5,1), childNum=0})

    G_addSp(self.bgSp, ccp(265, G_getH(self.bgSp)-190), warLandVoApi:getBuildDetailPic(self.buildKey), {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})

    self.contentBg:removeFromParentAndCleanup(true)
    self.contentBg = nil

    self:showContent()
end

function warLandBuildDetailSD:showContent()
    local function reSizeLayer()

        if self:checkCanRefresh() == false then
            do return end
        end

        self.bgLayer:setContentSize(CCSizeMake(self.dialogWidth, self.dialogHeight))
        self.titleLb:setPosition(ccp(self.dialogWidth / 2,self.dialogHeight - 22.5))
        self.closeBtnItem:setPosition(self.dialogWidth - 30,self.dialogHeight - 23)
        self.bgSp:setPosition(self.dialogWidth / 2, self.dialogHeight - 50)
    end

    if self.dType == 1 then
        self.dialogHeight = 550
        if self.tabType == 1 then -- 仓库页签，有摆放按钮，加50像素
            self.dialogHeight = 600
        end
        reSizeLayer()
        self:showInfoContent()
    elseif self.dType == 2 then
        self.dialogHeight = 850
        reSizeLayer()
        self:showUpgradeContent()
    end
end

function warLandBuildDetailSD:showInfoContent()

    if G_isNull(self.bgNode) == false then
        self.bgNode:removeFromParentAndCleanup(true)
        self.bgNode = nil
    end 
    
    self.bgNode = G_addNode(self.bgLayer, ccp(0, 0), {childNum=1})

    local curBuildKey = self.buildKey

    if self.buildKeyTb and self.buildKeyTb[self.infoSelectIdx] then
        curBuildKey = self.buildKeyTb[self.infoSelectIdx]
    end

    local buildCfg = warLandVoApi:getBuildCfg(curBuildKey)

    if buildCfg == nil then
        do return end
    end

    local titleBgSp = G_addSp(self.bgNode, ccp(self.dialogWidth/2, self.dialogHeight-255), "warLand_titleBg1.png", {noTouch=true, anchorCcp=ccp(0.5, 1), childNum=1})

    local lvBgSp = G_addSp(self.bgNode, ccp(G_getLS(205,150), G_getPy(titleBgSp)-18), "warLand_levelBg.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=2})

    G_addWrapLb(lvBgSp, ccp(G_getW(lvBgSp)/2,G_getH(lvBgSp)/2), buildCfg.l, 19, G_getW(lvBgSp), {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

    local nameLb = G_addLb(self.bgNode, ccp(G_getPx(lvBgSp)+35,G_getPy(lvBgSp)-2), warLandVoApi:getBuildNameStr(curBuildKey), G_getLS(25, 20), {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center", fColor=warLandVoApi:getBuildColor(curBuildKey), boldFlag=true})

    G_addWrapLb(titleBgSp, ccp(G_getW(titleBgSp)/2,4), getlocal("warLand_buildActiveDesc",{buildCfg.n,warLandVoApi:getBuildSetUpNum(curBuildKey)}), G_getLS(20, 16), G_getW(titleBgSp), {anchorCcp=ccp(0.5,0), childNum=1, lbType="center", lbTypeV="center"}) --,fColor=ccc3(94,101,112)

    local boomSp = G_addSp(self.bgNode, ccp(30, self.dialogHeight-60), "warLand_icon_boom.png", {noTouch=true, anchorCcp=ccp(0, 1), childNum=2 , scale=0.5})

    G_addLb(self.bgNode, ccp(G_getPx(boomSp)+G_getW(boomSp)*boomSp:getScale(),G_getPy(boomSp)-G_getH(boomSp)*boomSp:getScale()/2), "+"..buildCfg.z, 20, {anchorCcp=ccp(0,0.5), childNum=2})

    if warLandVoApi:checkBuildIsMaxLv(self.buildKey) == false then
        
        local function btnHandler(tag)
            if not G_checkClickEnable() then
                do return end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            self.infoSelectIdx = 3 - self.infoSelectIdx
            self:showInfoContent()
        end

        local replaceItem, btnMenu = G_addBtn(self.bgNode, self.layerNum, ccp(0,0), nil, "newUI_replaceFlag.png", "newUI_replaceFlag.png", btnHandler, {useBtn6=true, touchNum=6, childNum=1, anchorCcp=ccp(1,1), scale=1.5, tag=11})
        replaceItem:setPosition(self.dialogWidth-40, G_getPy(titleBgSp)-5)
    end
    
    if self.tabType == 1 then -- 仓库界面才有摆放按钮
        local function btnHandler(tag)
            if not G_checkClickEnable() then
                do return end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            if tag == 11 then
                if warLandVoApi:checkBuildLimitNum(curBuildKey) == false then
                    G_showTipsDialog(getlocal("warLand_prompt_1"))
                    do return end
                end
                local parent = self.parent
                self:close()
                if parent then
                    parent:close()
                end
                local params = {selectBuildKey=curBuildKey}
                eventDispatcher:dispatchEvent("warLand.city.refresh", params)
            elseif tag == 12 then
                warLandVoApi:showBuildResetSD(self.layerNum, self.parent, curBuildKey)
                self:closeNew()
            end
        end
        local btnItem1, btnMenu = G_addBtn(self.bgNode, self.layerNum, ccp(0,0), getlocal("warLand_setUp"), "newUI_btn5.png", "newUI_btn5.png", btnHandler, {useBtn6=true, touchNum=6, childNum=1, anchorCcp=ccp(0.5,0.5), tag=11})
        btnItem1:setPosition(self.dialogWidth/2, 50)

        if warLandVoApi:getBuildLv(curBuildKey) > 1 then

            btnItem1:setPosition(self.dialogWidth/2+120, 50)

            local btnItem2 = GetButtonItem6("newUI_btn4.png",btnHandler,getlocal("warLand_reset"),G_getLS(20,16))
            btnMenu:addChild(btnItem2)
            btnItem2:setAnchorPoint(ccp(0.5,0.5))
            btnItem2:setPosition(self.dialogWidth/2-120, 50)
            btnItem2:setTag(12)

        end
    end

    local attBgSp = G_addScale9Sp(self.bgNode, ccp(self.dialogWidth/2, self.dialogHeight-345), "warLand_attBg1.png",CCRect(13, 13, 2, 2), CCSizeMake(self.dialogWidth-10, 165), {anchorCcp=ccp(0.5,1), childNum=1})

    local attTitleBgSp = G_addSp(attBgSp, ccp(G_getW(attBgSp)/2, G_getH(attBgSp)), "newUI_titleBkg3.png", {noTouch=true, anchorCcp=ccp(0.5, 1), childNum=1})

    G_addWrapLb(attTitleBgSp, ccp(G_getW(attTitleBgSp)/2,G_getH(attTitleBgSp)/2), getlocal("warLand_buildAtt"), G_getLS(20,16), G_getW(attTitleBgSp), {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

    local attTb = warLandVoApi:getBuildAtt(curBuildKey)

    local rowHeight = 46
    local posY = G_getH(attBgSp) - G_getH(attTitleBgSp) - rowHeight/2
    for k, v in pairs(attTb) do
        
        if k % 2 == 0 then
            G_addScale9Sp(attBgSp, ccp(G_getW(attBgSp)/2,posY), "warLand_attBg2.png", CCRect(13, 13, 2, 2), CCSizeMake(G_getW(attBgSp)-20, rowHeight), {anchorCcp=ccp(0.5,0.5), childNum=1})
        end

        local attNameLb = G_addWrapLb(attBgSp, ccp(50, posY), v[1],  G_getLS(20,16), 250, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})

        local attValueLb = G_addLb(attBgSp, ccp(445,G_getPy(attNameLb)), redEquipVoApi:getEffectValueStr(v[3], v[2], true, nil, 4), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5), childNum=1, })

        if warLandVoApi:checkBuildIsMaxLv(self.buildKey) == true then

            attValueLb:setPositionX(400)

            G_addSp(attBgSp, ccp(485, G_getPy(attValueLb)), "eliteShip_max.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})
        end

        posY = posY - rowHeight
    end
end

function warLandBuildDetailSD:showUpgradeContent()

    if G_isNull(self.bgNode) == false then
        self.bgNode:removeFromParentAndCleanup(true)
        self.bgNode = nil
    end 
    
    self.bgNode = G_addNode(self.bgLayer, ccp(0, 0), {childNum=1})

    local buildKey = self.buildKey
    local buildCfg = warLandVoApi:getBuildCfg(buildKey)

    -- 满级提示切换到详情界面
    if warLandVoApi:checkBuildIsMaxLv(self.buildKey) == true then
        self.dType = 1
        self:showContent()
        do return end
    end

    if buildCfg == nil then
        do return end
    end

    local titleBgSp = G_addSp(self.bgNode, ccp(self.dialogWidth/2, self.dialogHeight-255), "warLand_titleBg1.png", {noTouch=true, anchorCcp=ccp(0.5, 1), childNum=1})

    G_addWrapLb(titleBgSp, ccp(G_getW(titleBgSp)/2,G_getH(titleBgSp)-20), warLandVoApi:getBuildNameStr(buildKey), G_getLS(25, 20), 200, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center", fColor=warLandVoApi:getBuildColor(buildKey), isBold=true})

    G_addWrapLb(titleBgSp, ccp(G_getW(titleBgSp)/2,5), getlocal("warLand_buildActiveDesc",{buildCfg.n,warLandVoApi:getBuildSetUpNum(buildKey)}), G_getLS(20, 16), G_getW(titleBgSp), {anchorCcp=ccp(0.5,0), childNum=1, lbType="center", lbTypeV="center"}) -- , fColor=ccc3(94,101,112)

    local curLv = buildCfg.l
    local nextLv = curLv + 1
    local nextBuildKey = buildCfg.u
    local nextBuildCfg = warLandVoApi:getBuildCfg(nextBuildKey)

    local lvArrowSp = G_addSp(self.bgNode, ccp(self.dialogWidth/2, G_getPy(titleBgSp)-G_getH(titleBgSp)-30), "newUI_arrow2.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=2, scale=0.3})

    local curLvBgSp = G_addSp(self.bgNode, ccp(G_getPx(lvArrowSp)-55, G_getPy(lvArrowSp)), "warLand_levelBg.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=2})

    G_addWrapLb(curLvBgSp, ccp(G_getW(curLvBgSp)/2,G_getH(curLvBgSp)/2), curLv, 19, G_getW(curLvBgSp), {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

    local nextLvBgSp = G_addSp(self.bgNode, ccp(G_getPx(lvArrowSp)+55, G_getPy(lvArrowSp)), "warLand_levelBg.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=2})

    G_addWrapLb(nextLvBgSp, ccp(G_getW(nextLvBgSp)/2,G_getH(nextLvBgSp)/2), nextLv, 19, G_getW(nextLvBgSp), {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

    local boomArrowSp = G_addSp(self.bgNode, ccp(self.dialogWidth/2, G_getPy(lvArrowSp)-42), "newUI_arrow2.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=2, scale=0.3})

    local curBoomSp = G_addSp(self.bgNode, ccp(G_getPx(boomArrowSp)-100, G_getPy(boomArrowSp)), "warLand_icon_boom.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=2 , scale=0.3})

    G_addLb(self.bgNode, ccp(G_getPx(curBoomSp)+G_getW(curBoomSp)/2*curBoomSp:getScale(),G_getPy(curBoomSp)), "+"..buildCfg.z, 20, {anchorCcp=ccp(0,0.5), childNum=2})

    local nextBoomSp = G_addSp(self.bgNode, ccp(G_getPx(boomArrowSp)+35, G_getPy(boomArrowSp)), "warLand_icon_boom.png", {noTouch=true, anchorCcp=ccp(0, 0.5), childNum=2 , scale=0.3})

    G_addLb(self.bgNode, ccp(G_getPx(nextBoomSp)+G_getW(nextBoomSp)*nextBoomSp:getScale(),G_getPy(nextBoomSp)), "+"..nextBuildCfg.z, 20, {anchorCcp=ccp(0,0.5), childNum=2, fColor=G_ColorEquipGreen})

    local attBgSp = G_addScale9Sp(self.bgNode, ccp(self.dialogWidth/2, self.dialogHeight-425), "warLand_attBg1.png",CCRect(13, 13, 2, 2), CCSizeMake(self.dialogWidth-10, 180), {anchorCcp=ccp(0.5,1), childNum=1})

    local attTitleBgSp = G_addSp(attBgSp, ccp(G_getW(attBgSp)/2, G_getH(attBgSp)), "newUI_titleBkg3.png", {noTouch=true, anchorCcp=ccp(0.5, 1), childNum=1})

    G_addWrapLb(attTitleBgSp, ccp(G_getW(attTitleBgSp)/2,G_getH(attTitleBgSp)/2), getlocal("warLand_buildAtt"), G_getLS(20,16), G_getW(attTitleBgSp), {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

    local curAttTb = warLandVoApi:getBuildAtt(buildKey)
    local nextAttTb = warLandVoApi:getBuildAtt(nextBuildKey)
    local rowHeight = 46
    local posY = G_getH(attBgSp) - G_getH(attTitleBgSp) - rowHeight/2
    for k, v in pairs(curAttTb) do
        
        if k % 2 == 0 then
            G_addScale9Sp(attBgSp, ccp(G_getW(attBgSp)/2,posY), "warLand_attBg2.png", CCRect(13, 13, 2, 2), CCSizeMake(G_getW(attBgSp)-20, rowHeight), {anchorCcp=ccp(0.5,0.5), childNum=1})
        end

        local attNameLb = G_addWrapLb(attBgSp, ccp(50, posY), v[1], G_getLS(20,16), 250, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})

        G_addLb(attBgSp, ccp(380,G_getPy(attNameLb)), redEquipVoApi:getEffectValueStr(v[3], v[2], true, nil, 4), G_getLS(20,16), {anchorCcp=ccp(1,0.5), childNum=1})

        G_addSp(attBgSp, ccp(405, G_getPy(attNameLb)), "newUI_arrow5.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})

        G_addLb(attBgSp, ccp(430,G_getPy(attNameLb)), redEquipVoApi:getEffectValueStr(nextAttTb[k][3], nextAttTb[k][2], true, nil, 4), G_getLS(20,16), {anchorCcp=ccp(0,0.5), childNum=1, fColor=G_ColorEquipGreen})

        posY = posY - rowHeight
    end

    local needBgSp = G_addScale9Sp(self.bgNode, ccp(self.dialogWidth/2, G_getPy(attBgSp)-G_getH(attBgSp)-10), "warLand_attBg1.png",CCRect(13, 13, 2, 2), CCSizeMake(self.dialogWidth-10, 125), {anchorCcp=ccp(0.5,1), childNum=1})

    local needTitleBgSp = G_addSp(needBgSp, ccp(G_getW(needBgSp)/2, G_getH(needBgSp)), "newUI_titleBkg3.png", {noTouch=true, anchorCcp=ccp(0.5, 1), childNum=1})

    G_addWrapLb(needTitleBgSp, ccp(G_getW(needTitleBgSp)/2,G_getH(needTitleBgSp)/2), getlocal("domainTech_upgradeNeed"), G_getLS(20,16), G_getW(needTitleBgSp), {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

    local cellBgSp = G_addScale9Sp(needBgSp, ccp(G_getW(needBgSp)/2,10), "warLand_attBg2.png", CCRect(13, 13, 2, 2), CCSizeMake(G_getW(needBgSp)-20, 80), {anchorCcp=ccp(0.5,0), childNum=1})

    local propItem = FormatItem(buildCfg.c, nil, true)[1]
    G_addItem(cellBgSp, self.layerNum, ccp(40, G_getH(cellBgSp)/2), 60, propItem, {anchorCcp=ccp(0,0.5),touchNum=6,childNum=2,isShowNum=false})

    G_addWrapLb(cellBgSp, ccp(120,G_getH(cellBgSp)/2), propItem.name, G_getLS(20,16), 200, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})

    local hasNum = warLandVoApi:getBuildNum(propItem.key)
    local needNum = propItem.num
    local numLbColor = (hasNum >= needNum) and G_ColorEquipGreen or G_ColorRedFlower
    G_addLb(cellBgSp, ccp(450, G_getH(cellBgSp)/2), getlocal("ac_redbagback_lb3",{hasNum, needNum}), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5), childNum=1, fColor=numLbColor})

    local function btnHandler()
        if not G_checkClickEnable() then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if hasNum < needNum then
            G_showTipsDialog(getlocal("backstage30055"))
            do return end
        end

        if buildCfg.t ~= 1 and nextLv > warLandVoApi:getMainBuildLv() then
            G_showTipsDialog(getlocal("warLand_prompt_4"))
            do return end
        end

        local function rCallBack()
            if self:checkLayerValid() == false then
                do return end
            end
            G_showTipsDialog(getlocal("aiTroops_lb18"))
            G_addOneEff(self.bgSp, ccp(265, G_getH(self.bgSp)-190), 10, "relic_eff_gradeUp", {delay = 0.1, childNum=1, blendInfo={GL_SRC_ALPHA,GL_ONE}, isOne=true, anchorCcp=ccp(0.5,105/400)})
            self.buildKey = nextBuildKey
            self:showUpgradeContent()
            self.upFlag = true
        end
        warLandVoApi:requestUpgrade(rCallBack, self.gridKey)
    end

    G_addBtn(self.bgNode, self.layerNum, ccp(self.dialogWidth/2, 60), getlocal("upgradeBuild"), "newUI_btn4.png", "newUI_btn4.png", btnHandler, {useBtn6=true, touchNum=6, childNum=1, anchorCcp=ccp(0.5,0.5)})
end

-- 关闭之前判断是否有回调处理
function newSmallDialog:closeNew()
    if self.upFlag and self.closeCallBack then
        self.closeCallBack(self.buildKey)
    end
    self:close()
end

