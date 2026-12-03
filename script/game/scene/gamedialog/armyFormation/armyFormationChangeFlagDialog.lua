-- 更换槽位装配的旗帜印记弹板
armyFormationChangeFlagDialog=commonDialog:new()

function armyFormationChangeFlagDialog:new(layerNum, posNum, callBackFunc)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    nc.layerNum=layerNum
    nc.posNum=posNum -- 哪个槽位
    nc.callBackFunc=callBackFunc -- 刷新回调
    nc.refreshTime=0 -- 判断是不是第一次打开界面

    return nc
end

function armyFormationChangeFlagDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    if self.bgLayer then
        self.bgLayer:setOpacity(0)
    end
    self.selectBgTb = {}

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
    G_addLb(titleBg, ccp(G_getW(titleBg)/2, 60), getlocal("armyFormation_lb_flagChange"), G_getLS(24, 22), {anchorCcp=ccp(0.5,0.5), childNum=1, fColor=G_subTitleColor})
    self.titleBg = titleBg
    -- 主体内容
    self:initMainContent()
end

function armyFormationChangeFlagDialog:initMainContent()
    self.tvW=G_SW
    self.tvH=self.titleBg:getPositionY() - 70

    -- 弧形的背景
    local bigFlagBg = G_addSp_noPlist(self.bgLayer, "public/armyFormation/armyFormation_SD_bkg1.png", ccp(285, self.tvH), {anchorCcp=ccp(0, 1), childNum=2, scale=2.0})
    local move=CCMoveTo:create(0.7, ccp(125, self.tvH))
    local fadeIn=CCFadeIn:create(0.7)
    local spawn=CCSpawn:createWithTwoActions(move,fadeIn)
    local seq = G_getActionSequence({spawn})
    bigFlagBg:runAction(seq)

    local cellH=self.tvH
    local flagInfo = armyFormationVoApi:getFlagInfo(self.posNum)
    self.imprintTb = armyFormationVoApi:getImprintTbCfgByPos(self.posNum)
    self.flagInfo = flagInfo
    self.oldImprintId = flagInfo[1]
    self.selectImprintId = self:getCurImprintId()

    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,0), nil, CCSizeMake(self.tvW, self.tvH), callFun, callFun2, cellH, 1, {childNum=3})
end

function armyFormationChangeFlagDialog:getCurImprintId()
    local selectId
    if self.flagInfo[1] and self.flagInfo[1] == "" then -- 没装任何印记的话给个默认值（默认第一个）
        selectId = self.imprintTb[1]
    else
        selectId = self.flagInfo[1]
    end
    return selectId
end

function armyFormationChangeFlagDialog:tvHandler(cell,idx,cellH)
    local flagLv = self.flagInfo[2] or 0 -- 当前旗帜等级
    local flagCfg = armyFormationVoApi:getConfig("flagList")["f"..self.posNum]
    local maxLv = SizeOfTable(flagCfg) - 1 -- 旗帜最大等级 （默认0级）
    -- 旗帜图标
    local flagFrame = G_addSp(cell, ccp(150, cellH - 260), "armyFormation_equipBg.png", {anchorCcp=ccp(0.5, 0.5), childNum=2})
    self:refreshImprintIcon(flagFrame)
    
    -- 按钮 更换旗帜装配的印记
    local function changeFunc()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if self.oldImprintId == self.selectImprintId then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("armyFormation_lb_noChange"),28)
            do return end
        end

        self.oldImprintId = self.selectImprintId
        local function reqCallBack()
            self:refreshUI()
            if self.callBackFunc then
                self.callBackFunc()
            end
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("armyFormation_lb_changeSuccess"),28)
        end
        armyFormationVoApi:wearAtttrbute(self.posNum, self.selectImprintId, reqCallBack)
    end
    local btnChange = G_addBtn(flagFrame, self.layerNum, ccp(G_getW(flagFrame)/2, 70), getlocal("armyFormation_lb_changeConfirm"), "newUI_btn3.png", "newUI_btn3.png", changeFunc, {anchorCcp=ccp(0.5, 1), childNum=2, touchNum=1})

    -- 可选择的旗帜列表
    self:addFlagList(cell, cellH)
    self.refreshTime = self.refreshTime + 1
end

-- 旗帜列表
function armyFormationChangeFlagDialog:addFlagList(parent, cellH)
    local sx = 10
    local sy = G_is5x(0, 20)
    local posCfg = {
        ccp(285 + sx, cellH - 80 + sy),
        ccp(300 + sx, cellH - 190 + sy),
        ccp(305 + sx, cellH - 300 + sy),
        ccp(295 + sx, cellH - 410 + sy),
        ccp(280 + sx, cellH - 520 + sy),
        ccp(255 + sx, cellH - 630 + sy),
        ccp(225 + sx, cellH - 740 + sy),
    }

    for i = 1, #self.imprintTb, 1 do
        self:addFlagIcon(parent, posCfg[i], i, 2)
    end
end

-- 旗帜信息（图标、名字、等级、属性）
function armyFormationChangeFlagDialog:addFlagIcon(parent, pos, index, childNum)
    local imprintId = self.imprintTb[index]
    local fontSize = G_getLS(20, 16)
    local function selectHandler(object,name,tag)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self.selectImprintId = imprintId
        self:refreshUI()
    end

    local function addInfoDetail(flagBg)
        -- 图标
        local commonIconBg = G_addSp(flagBg, ccp(38, G_getH(flagBg)/2), "armyFormation_imprintIconBg.png", {anchorCcp=ccp(0.5, 0.5), scale=0.5, childNum=1})
        local imprintIconStr = armyFormationVoApi:getImprintIcon(imprintId)
        G_addSp(commonIconBg, getCenterPoint(commonIconBg), imprintIconStr, {anchorCcp=ccp(0.5, 0.5), scale=1, childNum=1})
        
        local lbBeginX = G_getLS(85, 75) 
        -- 名字、等级
        local topLbY = G_getH(flagBg)/2 + 15
        local nameStr = armyFormationVoApi:getImprintNameById(imprintId)
        local flagLv = self.flagInfo[2]
        local lvStr = G_LV()..flagLv

        local nameLb = G_addLb(flagBg, ccp(lbBeginX, topLbY), nameStr, fontSize, {anchorCcp=ccp(0, 0.5)})
        local lvLb = G_addLb(flagBg, ccp(nameLb:getPositionX() + G_getW(nameLb) + 10, topLbY), lvStr, fontSize, {anchorCcp=ccp(0, 0.5)})
        -- 属性文字描述
        local botLbY = G_getH(flagBg)/2 - 15
        local attData = armyFormationVoApi:getFlagAttDesc(self.posNum, flagLv, imprintId)
        if attData then
            local attNameStr = attData.name
            local attValueStr = attData.value
            local attStr = attData.str

            -- local attNameLb = G_addLb(flagBg, ccp(lbBeginX, botLbY), attNameStr, fontSize, {anchorCcp=ccp(0, 0.5), childNum=1, fColor=G_subTitleColor})
            -- local attValueLb = G_addLb(flagBg, ccp(attNameLb:getPositionX() + G_getW(attNameLb) + 15, botLbY), "+"..attValueStr, fontSize, {anchorCcp=ccp(0,0.5), childNum=1, fColor=G_subTitleColor})
            -- local attLb = G_addLb(flagBg, ccp(lbBeginX, botLbY), attStr, fontSize, {anchorCcp=ccp(0,0.5), childNum=1, fColor=G_subTitleColor})
            local attLb = G_addWrapLb(flagBg, ccp(lbBeginX, botLbY), attStr, fontSize, G_getW(flagBg) - lbBeginX - 10, {anchorCcp=ccp(0,0.5), childNum=1, fColor=G_subTitleColor})
        end
        local selectFrame = G_addSp(flagBg, ccp(0, G_getH(flagBg)/2), "newUI_tech_arrow.png", {anchorCcp=ccp(1,0.5), childNum=3})
        selectFrame:setVisible(false)
        self.selectBgTb[imprintId] = selectFrame
        if self.selectImprintId == imprintId then
            selectFrame:setVisible(true)
        end
    end

    local attBg = G_addSp(parent, ccp(pos.x + 168, pos.y), "armyFormation_skillBg.png", {anchorCcp=ccp(0, 0.5), scale=1, layerNum=self.layerNum,touchNum=2,callFun=selectHandler, childNum=childNum, opacity=0})
    
    if self.refreshTime <= 0 then
        local delayTime = 0.4 + (index - 1) * (0.1 + 0.3)
        local function moveCallBack()
            addInfoDetail(attBg)
        end
        local delay= CCDelayTime:create(delayTime)
        local move=CCMoveTo:create(0.3, ccp(pos.x, pos.y))
        local fadeIn=CCFadeIn:create(0.3)
        local spawn=CCSpawn:createWithTwoActions(move,fadeIn)
        local callFunc=CCCallFuncN:create(moveCallBack)
        local seq = G_getActionSequence({delay, spawn,callFunc})
        attBg:runAction(seq)
    else
        attBg:setPosition(pos)
        attBg:setOpacity(255)
        addInfoDetail(attBg)
    end

end

-- 刷新选中状态
function armyFormationChangeFlagDialog:refreshSelectBgShow()
    for k, v in pairs(self.selectBgTb) do
        if v then
            v:setVisible(self.selectImprintId == k)
        end
    end
end

-- 装配的印记图标刷新
function armyFormationChangeFlagDialog:refreshImprintIcon(parent)   
    local slotBgStr = "armyFormation_posBg1_"..self.posNum..".png"
    -- 槽位底图
    local iconBg = G_addSp(parent, getCenterPoint(parent), slotBgStr, {anchorCcp=ccp(0.5, 0.5), scale=1, tag=posIndex})
    -- 装配的印记
    local imprintLv = self.flagInfo[2]
    if self.selectImprintId ~= "" then
        local imprintIconStr = armyFormationVoApi:getImprintIcon(self.selectImprintId)
        G_addSp(iconBg, getCenterPoint(iconBg), imprintIconStr, {anchorCcp=ccp(0.5, 0.5), scale=1, childNum=1})
    end
    -- 槽位等级
    if imprintLv then
        local lvBg = G_addSp(iconBg, ccp(G_getW(iconBg)/2, 0), "armyFormation_numBg.png", {anchorCcp=ccp(0.5, 0.5), scale=1, childNum=2})
        G_addLb(lvBg, getCenterPoint(lvBg), imprintLv, 18, {anchorCcp=ccp(0.5,0.5)})
    end
end

-- 界面刷新
function armyFormationChangeFlagDialog:refreshUI()
    if self:checkCanRefresh() == true and self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function armyFormationChangeFlagDialog:dispose()
    G_rj("public/armyFormation/armyFormation_bkg2.jpg")
    G_rj("public/armyFormation/armyFormation_SD_bkg1.png")
    self.refreshTime = 0
    self.oldImprintId = nil
    self.selectImprintId = nil
    self.imprintTb = nil
    self.selectBgTb = nil
    self.flagInfo = nil
    self.tvW = nil 
    self.tvH = nil
    self.tv = nil
    self.titleBg = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    self = nil   
end