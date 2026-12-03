-- 天梯科技 科技升级小弹板
warTechUpLvSD=newSmallDialog:new()

function warTechUpLvSD:new(techId, callBack)
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.techId = techId
    nc.callBack = callBack
    nc.selectTb = {}

    G_ap("public/warTech/warTechImages2")

	return nc
end

function newSmallDialog:disposeOther()
    G_rp("public/warTech/warTechImages2")

    if self.callBack then
        self.callBack()
    end
    self.selectTb = {}
end

function warTechUpLvSD:initContent()
    self.techConfig = warTechVoApi:getTechCfg(self.techId)
    self:addContent() -- 主体内容
end

function warTechUpLvSD:addContent()
    if self.contentLayer then
        self.contentLayer:removeFromParentAndCleanup(true)
        self.contentLayer = nil
    end
    self.contentLayer = CCLayer:create()
    self.contentLayer:setContentSize(CCSizeMake(self.dialogWidth, self.dialogHeight))
    self.contentLayer:setPosition(ccp(0, 0))
    self.bgLayer:addChild(self.contentLayer)

    local techLv = warTechVoApi:getTechLvData(self.techId)
    local maxLv = self.techConfig.maxLv

    local bgH = 180
    -- if maxLv > 3 then
    --     bgH = bgH + (maxLv - 3)*30
    -- end

    -- 科技等级信息展示
    local infoBg = G_addScale9Sp(self.contentLayer, ccp(self.dialogWidth/2, self.dialogHeight - 65), "newUI_bkg22.png",CCRect(20, 20, 1, 1), CCSizeMake(self.dialogWidth-15, bgH), {anchorCcp=ccp(0.5, 1), childNum=1, opacity=255*0.2})
    -- 图标底板
    local iconX, iconY = 78, G_getH(infoBg)/2+30

    local showType = self.techConfig.showType -- 展示样式

    local iconScale = 1
    if showType == 2 then
        iconScale = 0.6
    end

    local bgStr = "warTech_iconBg2"..showType..".png"-- 图标背景
    local iconBg = G_addSp(infoBg, ccp(iconX, iconY), bgStr, {scale=iconScale, anchorCcp=ccp(0.5,0.5), childNum=1})

    -- 图标
    local iconStr, nameStr = warTechVoApi:getTechNameAndIcon(self.techId)
    local techIcon = G_addSp(iconBg, getCenterPoint(iconBg), iconStr, {anchorCcp=ccp(0.5,0.5)})

    -- 等级
    local lvStr = getlocal("ac_redbagback_lb3",{techLv, maxLv})
    local lvLb = G_addLb(infoBg, ccp(iconX, iconY-60), lvStr, G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=2})

    -- 强度
    local groupIndex = tonumber(string.sub(self.techId, 2, 2))
    if groupIndex == 1 then
        local QD = warTechVoApi:getTechQD(self.techId)
        G_addLb(infoBg, ccp(iconX, lvLb:getPositionY()-G_getH(lvLb)/2-20), getlocal("warAirShip_streng_qd", {QD}), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=3})
    end

    -- 科技描述
    local descLbX, descLbY = 340, G_getH(infoBg)-20
    local descStr = warTechVoApi:getTechDesc(self.techId, techLv)
    local descLb = G_addWrapLb(infoBg, ccp(descLbX, descLbY), descStr, G_getLS(20, 18), 350, {anchorCcp=ccp(0.5, 1), childNum=2, lbType="left", fColor=G_ColorGreenNew})

    -- 各个等级属性效果
    if self.techConfig.changeValueIndex and self.techConfig.maxLv > 1 then
        local beginY = math.min(G_getH(infoBg)/2, descLbY-G_getH(descLb)-20)
        local beginX = descLbX - G_getW(descLb)/2

        for i = 1, maxLv, 1 do
            local attStr = warTechVoApi:getTechAttValueStr(self.techId, i) -- 属性效果
    
            local valueStr = attStr
            if i < maxLv then
                valueStr = attStr..","
            end
            local lvLb = G_addLb(infoBg, ccp(beginX, beginY), valueStr, G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=2, fColor=G_ColorGreenNew})
            if i ~= techLv then
                lvLb:setColor(ccc3(168, 168, 168))
            end
    
            beginX = beginX + G_getW(lvLb) + 15
        end
    end
    
    -- 消耗展示 && 按钮
    if techLv >= maxLv then
        self:addMaxShow()
    else
        local costBgY = infoBg:getPositionY()-G_getH(infoBg)-5
        self:addCostContent(costBgY)
    end
end

function warTechUpLvSD:addMaxShow()
    G_addLb(self.contentLayer, ccp(self.dialogWidth/2, 135), getlocal("infoStation_mInfo_max"), G_getLS(28,24), {anchorCcp=ccp(0.5,0.5)})
end

function warTechUpLvSD:addCostContent(bgY)
    local bgH = 165
    local costBg = G_addScale9Sp(self.contentLayer, ccp(self.dialogWidth/2, bgY), "newUI_bkg9.png", CCRect(9,9,2,2), CCSizeMake(self.dialogWidth-15, bgH), {anchorCcp=ccp(0.5, 1), childNum=1})
    
    local titleBg = G_addSp(costBg, ccp(G_getW(costBg)*0.5,G_getH(costBg)), "newUI_titleBkg3.png", {anchorCcp=ccp(0.5,1)})
    G_addLb(titleBg, G_getC(titleBg), getlocal("heroUpgradeCost"), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5)})

    local costTb = warTechVoApi:getTechUpgradeCost(self.techId)
    local costPropNum = SizeOfTable(costTb)
    local iconY = 80
    local iconSize = 80
    local iconInterval = 40
    local iconBeginX = (self.dialogWidth - costPropNum*iconSize - iconInterval*(costPropNum-1))/2 + iconSize/2
    local needExpProp
    local propEnough = true
    local propName = ""
    for k, v in pairs(costTb) do
        local subKey = string.sub(v.key, 1, 1)

        local itemIcon = G_getItemIcon(v, iconSize, true, self.layerNum)
        itemIcon:setAnchorPoint(ccp(0.5, 0.5))
        itemIcon:setPosition(ccp(iconBeginX, iconY))
        itemIcon:setTouchPriority(-(self.layerNum-1)*20-5)
        costBg:addChild(itemIcon, 1)

        -- 拥有数量
        local ownNum = warTechVoApi:getPropNum(v.key)
        local ownNumLb = G_addLb(costBg, ccp(iconBeginX, iconY - iconSize/2 - 18), getlocal("ac_redbagback_lb3", {ownNum, v.num}), G_getLS(20,18), {anchorCcp=ccp(0.5, 0.5)})

        if subKey == "p" then
            if ownNum < v.num then
                propEnough = false
                propName = v.name
                ownNumLb:setColor(G_ColorRed)
            end
        elseif subKey == "e" then
            if v.key == "exp6" and ownNum >= 0 then
                if ownNum < v.num then
                    local costProp = G_clone(v)
                    costProp.num = v.num - ownNum

                    needExpProp = costProp
                end
            else
                needExpProp = v
            end
            
            local curAddExp = self:countAddExp(self.selectTb, v.key)
            ownNumLb:setString(getlocal("ac_redbagback_lb3", {curAddExp, v.num}))
            if curAddExp < v.num then
                ownNumLb:setColor(G_ColorRed)
            else
                ownNumLb:setColor(G_ColorWhite)
            end
        end

        iconBeginX = iconBeginX + iconSize + iconInterval
    end

    -- 按钮
    local techLv = warTechVoApi:getTechLvData(self.techId)
    local maxLv = self.techConfig.maxLv
    local btnY = -50
    if techLv >= maxLv then
        G_addLb(costBg, ccp(self.dialogWidth/2, btnY), getlocal("infoStation_mInfo_max"), G_getLS(28,24), {anchorCcp=ccp(0.5,0.5)})
    else
        local function refreshFun()
            if G_checkCanRrefreshAfterRequest(self) == true then
                self:addContent()
            end
        end
        local function btnTouch(tag, obj)
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            if propEnough == false then
                G_showTipsDialog(getlocal("warTech_lb_propNotEnough1", {propName}))
                do return end
            end

            if tag == 1 then -- 选船 || 选资源
                if needExpProp == nil then
                    G_showTipsDialog(getlocal("warTech_lb_withoutPoint"))
                    do return end
                end
                local function selectCallBack(data)
                    self.selectTb = data
                    refreshFun()
                end

                if needExpProp.key == "exp6" then -- 资源
                    warTechVoApi:showSelectResourceSD(self.layerNum+1, needExpProp, selectCallBack)
                else -- 船
                    warTechVoApi:showSelectShipSD(self.layerNum+1, needExpProp, selectCallBack)
                end
            elseif tag == 2 then -- 升级
                local function upgradeCallBack()
                    if G_checkCanRrefreshAfterRequest(self) == true then
                        self.selectTb = {}
                        -- 升级特效
                        G_addOneEff(self.bgLayer, ccp(self.dialogWidth/2, -115), 10, "warTech_upLvEff_", {startIdx=1,blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=true, callBack=refreshFun, anchorCcp=ccp(0.5, 0)})
                    end
                end
                if needExpProp then
                    local ownNum = warTechVoApi:getPropNum(needExpProp.key)
                    local tempAddExp = self:countAddExp(self.selectTb, needExpProp.key)
                    if tempAddExp - ownNum >= needExpProp.num then
                        warTechVoApi:study(self.techId, self.selectTb, upgradeCallBack)
                    else
                        G_showTipsDialog(getlocal("ac_gpsj_lb8", {needExpProp.name}))
                        do return end
                    end
                else
                    warTechVoApi:study(self.techId, self.selectTb, upgradeCallBack)
                end

            end
        end
        -- 选择按钮
        local btnExchange
        if self.techConfig.showType == 1 then
            btnExchange = G_addBtn(costBg, self.layerNum, ccp(self.dialogWidth/2 - 130, btnY), getlocal("warTech_lb_btnExchange"), "newUI_btn5.png", "newUI_btn5.png", btnTouch, {anchorCcp=ccp(0.5, 0.5), tag=1, childNum=2})
        end
        -- 升级按钮
        local btnX = self.dialogWidth/2
        if btnExchange then
            btnX = self.dialogWidth/2 + 130
        end
        G_addBtn(costBg, self.layerNum, ccp(btnX, btnY), getlocal("upgradeBuild"), "newUI_btn4.png", "newUI_btn4.png", btnTouch, {anchorCcp=ccp(0.5, 0.5), tag=2, childNum=2})
    end
end

function warTechUpLvSD:countAddExp(selectData, expKey)
    local exchangeCfg = warTechVoApi:getExchangeCfg(expKey)
    local addExp = 0
    if expKey == "exp6" then
        local ownExpNum = warTechVoApi:getPropNum(expKey)
        addExp = addExp + ownExpNum
    end
    for k,v in pairs(self.selectTb) do
        -- 兑换比例
        local cfgEach = exchangeCfg[k]
        local eachAdd = cfgEach.getNums * (v/cfgEach.needNums)
        addExp = addExp + eachAdd
    end
    return addExp
end