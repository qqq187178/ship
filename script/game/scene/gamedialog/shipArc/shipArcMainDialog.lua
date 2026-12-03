-- 舰队档案主界面
shipArcMainDialog=commonDialog:new()

function shipArcMainDialog:new(closeCallBack)
    local nc={}
    nc.docNum = 8
    nc.closeCallBack = closeCallBack
    nc.selectTypeIdx = 1
    nc.shipTypeTb = {1, 2, 4, 8}
    nc.eachLineAttNum = 2


    setmetatable(nc,self)
    self.__index=self

    G_ap("public/shipArc/shipArcImages")
    G_ap("public/shipArc/shipArcEff1")

    return nc
end

function shipArcMainDialog:dispose()
    G_rp("public/shipArc/shipArcImages")
    G_rp("public/shipArc/shipArcEff1")
    G_rj("public/shipArc/shipArc_mainBg.jpg")

    if self.closeCallBack then
        self.closeCallBack()
    end

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    self = nil
end

function shipArcMainDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    self.selectShipType = self.shipTypeTb[self.selectTypeIdx] -- 当前展示属性的船类型

    -- 背景
    G_addSp_noPlist(self.bgLayer, "public/shipArc/shipArc_mainBg.jpg", ccp(G_SW*0.5, G_SH-80), {anchorCcp=ccp(0.5, 1), childNum=0})

    -- i
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW - 35, G_SH-105), 3, "shipArc_info",{touchNum=4, childNum=4, paramTb={{}, {}, {}}})

    self.docNodePosCfg = {
        ccp(G_SW/2-205, G_SH-252), ccp(G_SW/2-205, G_SH-479),ccp(G_SW/2-70, G_SH-252),ccp(G_SW/2-70, G_SH-479),
        ccp(G_SW/2+70, G_SH-252),ccp(G_SW/2+70, G_SH-479),ccp(G_SW/2+205, G_SH-252),ccp(G_SW/2+205, G_SH-479)
    }
    -- 档案
    for i = 1, self.docNum, 1 do
        self:refreshDocNode(i)
    end
    -- 套装效果
    local showSuitCfg = {
        {num=4, pos=ccp(G_SW/2-63, G_SH-655)},
        {num=8, pos=ccp(G_SW/2+63, G_SH-655)}
    }
    local function showSuitInfo(a, b, tag)
        PlayEffect(audioCfg.mouseClick)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end

        shipArcVoApi:showSuitInfoSD(self.layerNum+1, tag)
    end
    for i = 1, #showSuitCfg, 1 do
        self["suitIcon"..i] = G_addSp(self.bgLayer, showSuitCfg[i].pos, "shipArc_suitIcon"..i..".png", {anchorCcp=ccp(0.5, 0.5), layerNum=self.layerNum, touchNum=3, callFun=showSuitInfo, tag=showSuitCfg[i].num})
    end
    -- 属性
    self.attTitleBg1 = G_addSp(self.bgLayer, ccp(G_SW/2, G_is5x(G_SH-793, G_SH-720)), "shipArc_attTitleBg.png", {anchorCcp=ccp(0.5, 0.5)})
    local titleLb = G_addLb(self.attTitleBg1, getCenterPoint(self.attTitleBg1), getlocal("shipType_all"), G_getLS(20, 18), {anchorCcp=ccp(0.5,0.5), fColor=ccc3(183, 241, 255)})
    self:refreshSuitAtt()
    self.attTitleBg2 = G_addSp(self.bgLayer, ccp(G_SW/2, G_is5x(G_SH-903, G_SH-830)), "shipArc_attTitleBg.png", {anchorCcp=ccp(0.5, 0.5)})
    self.shipTypeLb = G_addLb(self.attTitleBg2, getCenterPoint(self.attTitleBg2), getlocal("ac_hllx_ship_name"..self.selectShipType), G_getLS(20, 18), {anchorCcp=ccp(0.5,0.5), fColor=ccc3(183, 241, 255)})
    self:refreshDocAtt()
end

-- 刷新套装属性加成
function shipArcMainDialog:refreshSuitAtt()
    if self.suitAttNode and G_isNull(self.suitAttNode) == false then
        self.suitAttNode:removeFromParentAndCleanup(true)
        self.suitAttNode = nil
    end
    local nodeW, nodeH = G_SW, 75
    local attNode = CCNode:create()
    attNode:setAnchorPoint(ccp(0.5, 1))
    attNode:setPosition(ccp(G_SW/2, self.attTitleBg1:getPositionY()-G_getH(self.attTitleBg1)/2))
    attNode:setContentSize(CCSizeMake(nodeW, nodeH))
    self.bgLayer:addChild(attNode, 2)


    local eachLineH = 35
	local suitAtt = shipArcVoApi:getSuitAttAll()
    local attInfo = armyUniformTechVoApi:formatCurAtt(suitAtt)
	local lineNum = SizeOfTable(attInfo)
    if lineNum <= 0 then
        G_addLb(attNode, ccp(nodeW/2, nodeH/2), getlocal("tactical_pos_addAtt_no"), G_getLS(20, 18), {anchorCcp=ccp(0.5,0.5)})
    else
        local cellH = 30
        local hangNum = math.ceil(lineNum/self.eachLineAttNum)
        local attBeginY = nodeH-15
        for index = 1, hangNum, 1 do            
            local nLbX = {G_getLS(155, 45), 365}
            local vLbX = {225, G_getLS(435, 535)}

            for i = 1, self.eachLineAttNum, 1 do
                local attIndex = (index-1)*self.eachLineAttNum+i
                if attInfo[attIndex] then
                    local attData = attInfo[attIndex]                   
                    local nLb = G_addLb(attNode, ccp(nLbX[i], attBeginY), attData.nStr, 16, {anchorCcp=ccp(0, 0.5), childNum=1, fColor=ccc3(211, 211, 211)})
                    local vLb = G_addLb(attNode, ccp(vLbX[i], attBeginY), attData.vStr, 18, {anchorCcp=ccp(0, 0.5), childNum=1, fColor=G_ColorGreenNew})
                end
            end

            attBeginY = attBeginY - cellH
        end
    end
    self.suitAttNode = attNode
end

-- 刷新档案属性加成
function shipArcMainDialog:refreshDocAtt()
    -- 属性 tv
    local tvY = G_is5x(20, 0)
    local tvH = self.attTitleBg2:getPositionY()-G_getH(self.attTitleBg2)/2-tvY
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    local docAttTb = shipArcVoApi:getShipAttByType(self.selectShipType)
    self.docAttFormat = armyUniformTechVoApi:formatCurAtt(docAttTb)
    self.docAttTv = G_addTv(self.bgLayer,ccp(0,tvY),self.layerNum,CCSizeMake(G_SW,tvH),callFun,callFun2,190,1,{anchorCcp=ccp(0,0)})
    -- 左右切换按钮
    local btnY = tvY + tvH/2
    local function turnType(tag, obj)
        PlayEffect(audioCfg.mouseClick)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end

        if tag == 11 then -- 左滑
            if self.selectTypeIdx == 1 then
                self.selectTypeIdx = #self.shipTypeTb
            else
                self.selectTypeIdx = self.selectTypeIdx - 1
            end
        elseif tag  == 12 then -- 右滑
            if self.selectTypeIdx == #self.shipTypeTb then
                self.selectTypeIdx = 1
            else
                self.selectTypeIdx = self.selectTypeIdx + 1
            end
        end
        self.selectShipType = self.shipTypeTb[self.selectTypeIdx]
        self.shipTypeLb:setString(getlocal("ac_hllx_ship_name"..self.selectShipType))

        self:refreshUI()
    end
    local leftBtn = G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW/2-225, btnY), "", "newUI_arrow_left.png", "newUI_arrow_left.png", turnType, {anchorCcp=ccp(0.5, 0.5),childNum=6,touchNum=5,tag=11})
    local rightBtn = G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW/2+225, btnY), "", "newUI_arrow_right.png", "newUI_arrow_right.png", turnType, {anchorCcp=ccp(0.5, 0.5),childNum=6,touchNum=5,tag=12})
end

function shipArcMainDialog:tvHandler(cell,idx,cellH)
	local lineNum = SizeOfTable(self.docAttFormat)
    if lineNum <= 0 then
        G_addLb(cell, ccp(G_SW/2, cellH/2), getlocal("tactical_pos_addAtt_no"), G_getLS(20, 18), {anchorCcp=ccp(0.5,0.5)})
    else
        local lineH = 30
        local hangNum = math.ceil(lineNum/self.eachLineAttNum)
        local attBeginY = cellH - G_is5x(35, 15)
        for index = 1, hangNum, 1 do            
            local nLbX = {G_getLS(155, 45), 365}
            local vLbX = {225, G_getLS(435, 535)}

            for i = 1, self.eachLineAttNum, 1 do
                local attIndex = (index-1)*self.eachLineAttNum+i
                if self.docAttFormat[attIndex] then
                    local attData = self.docAttFormat[attIndex]                   
                    local nLb = G_addLb(cell, ccp(nLbX[i], attBeginY), attData.nStr, 16, {anchorCcp=ccp(0, 0.5), childNum=1, fColor=ccc3(211, 211, 211)})
                    local vLb = G_addLb(cell, ccp(vLbX[i], attBeginY), attData.vStr, 18, {anchorCcp=ccp(0, 0.5), childNum=1, fColor=G_ColorGreenNew})
                end
            end

            attBeginY = attBeginY - lineH
        end
    end

end

function shipArcMainDialog:refreshDocNode(docIdx)
    if self["docNode"..docIdx] and G_isNull(self["docNode"..docIdx]) == false then
        self["docNode"..docIdx]:removeFromParentAndCleanup(true)
        self["docNode"..docIdx] = nil
    end

    local docNode = CCNode:create()
    docNode:setAnchorPoint(ccp(0.5,0.5))
    docNode:setPosition(self.docNodePosCfg[docIdx])
    docNode:setContentSize(CCSizeMake(1, 1))
    self.bgLayer:addChild(docNode, 2)

    -- 档案等级配置
    local allDocLvCfg = shipArcVoApi:getDocCfg(docIdx)

    local docInfo = shipArcVoApi:getEachArcData(docIdx)
    local docLv = docInfo[1] or 0 -- 档案等级
    local medalInfo = docInfo[2] or {0, 0, 0} -- 勋章等级
    
    local showQuality = docLv > 0 and allDocLvCfg[docLv].quality or 0 -- 品质
    local starNum = docLv > 0 and allDocLvCfg[docLv].star or 0  -- 星级
    
    -- 背景
    local function showLvInfo()
        PlayEffect(audioCfg.mouseClick)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end

        local function refreshFunc()
            self:refreshDocNode(docIdx)
            self:refreshUI()
        end

        shipArcVoApi:showLevelUpDialog(self.layerNum+1, docIdx, refreshFunc)
    end
    local bgSp = G_addSp(docNode, ccp(0, 0), "shipArc_docBg"..showQuality..".png", {anchorCcp=ccp(0.5, 0.5), layerNum=self.layerNum, touchNum=3, callFun=showLvInfo})

    -- 档案名字
    local shipType = allDocLvCfg[1].shiptype
    local docName = getlocal("ac_hllx_ship_name"..shipType)
    local docNameLb = G_addWrapLb(bgSp, ccp(G_getW(bgSp)/2, 26), docName, G_getLS(18,16), G_getW(bgSp)-20, {anchorCcp=ccp(0.5, 0.5), childNum=2,lbType="center", fColor = docLv > 0 and ccc3(116, 47, 13) or ccc3(45, 45, 45)})

    if docLv <= 0 then
        -- 加成属性类型
        local attKey
        for k, v in pairs(allDocLvCfg[1].attr) do
            attKey = k
        end
        G_addSp(bgSp, ccp(29, G_getH(bgSp)-34), "shipArc_mainAttIcon_"..attKey..".png", {anchorCcp=ccp(0.5, 0.5), noTouch=true})
    end

    -- 勋章
    local medalY = docNameLb:getPositionY()-46
    local spW = 24
    local spInterval = 7

    local beginPosX = (G_getW(bgSp) - (spW+spInterval)*3 + spInterval)/2 + spW/2
    for i = 1, 3, 1 do
        local medalPic, bgPic = shipArcVoApi:getMedalPic(docIdx, i)
        local mBg = G_addSp(bgSp, ccp(beginPosX+(i-1)*(spW+spInterval), medalY), bgPic, {anchorCcp=ccp(0.5, 0.5), childNum=3, scale=0.22, noTouch=true})
        G_addSp(mBg, getCenterPoint(mBg), medalPic, {anchorCcp=ccp(0.5, 0.5), childNum=3})
    end
    
    -- 星级
    if docLv > 0 then
        local starY = G_getH(bgSp)-17
        local spW2 = 20
        local spInterval2 = 0
        local beginPosX2 = 12
        for i = 1, starNum, 1 do
            G_addSp(bgSp, ccp(beginPosX2+(i-1)*(spW2+spInterval2), starY), "shipArc_star.png", {anchorCcp=ccp(0.5, 0.5), scale=0.45})
        end
    end
    -- 船图标
    local shipPic = docLv > 0 and "shipArc_ship_"..shipType..".png" or "shipArc_shipGray_"..shipType..".png"
    G_addSp(bgSp, ccp(G_getW(bgSp)/2, G_getH(bgSp)-85), shipPic, {anchorCcp=ccp(0.5, 0.5)})

    self["docNode"..docIdx] = docNode
end

-- 刷新属性展示部分
function shipArcMainDialog:refreshUI()
    if G_checkCanRrefreshAfterRequest(self) == true then
        -- 套装属性
        self:refreshSuitAtt()
        -- 档案属性
        local docAttTb = shipArcVoApi:getShipAttByType(self.selectShipType)
        self.docAttFormat = armyUniformTechVoApi:formatCurAtt(docAttTb)
        if self.docAttTv then
            self.docAttTv:reloadData()
        end
    end
end