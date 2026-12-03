strategyNormalExCenterSmallDialog = smallDialog:new()

function strategyNormalExCenterSmallDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    return nc
end


function strategyNormalExCenterSmallDialog:showSkillDetails(layerNum, titleStr, skillId,stype, upgradeCallback)
	local sd = strategyNormalExCenterSmallDialog:new()
    sd:initSkillDetails(layerNum, titleStr, skillId, stype, upgradeCallback)
    return sd
end

function strategyNormalExCenterSmallDialog:initSkillDetails(layerNum, titleStr, skillId, stype, upgradeCallback)
	self.layerNum = layerNum
    self.isUseAmi = true

    self.dialogLayer = CCLayer:create()
    
    -- 非面板区域的阴影
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    touchDialogBg:setTouchPriority( - (layerNum - 1) * 20 - 1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    touchDialogBg:setAnchorPoint(ccp(0.5, 0.5))
    touchDialogBg:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight / 2))
    self.dialogLayer:addChild(touchDialogBg)

    local function closeDialog()
    	self:close()
    end
    self.bgSize = CCSizeMake(536, 707)
    local function onClickClose()
        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        closeDialog()
    end
    local dialogBg, titleBg, titleLb, closeBtnItem, closeBtn = G_getNewDialogBg(self.bgSize, titleStr, 28, nil, self.layerNum, true, onClickClose, nil)
    self.bgLayer = dialogBg
    self.bgLayer:setContentSize(self.bgSize)
    self.bgLayer:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:setIsSallow(true)
    self.bgLayer:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight / 2))
    self.dialogLayer:addChild(self.bgLayer, 2)

    self:show()
    sceneGame:addChild(self.dialogLayer, self.layerNum)

    local skillCfgData = strategyCenterVoApi:getExData(skillId, stype)

    self.skillCfgData = skillCfgData

    if skillCfgData == nil then
    	do return end
    end
    local skillLevel = skillCfgData.curLevel
    self.skillLevel = skillLevel --当前等级
    local nameBg = LuaCCSprite:createWithSpriteFrameName("newUI_bkg24.png",function()end)
    -- nameBg:setContentSize(CCSizeMake(self.bgSize.width - 100, nameBg:getContentSize().height))
    nameBg:setAnchorPoint(ccp(0, 1))
    nameBg:setPosition(ccp(20, self.bgSize.height - 60))
    self.bgLayer:addChild(nameBg)
    local nameStr = getlocal(skillCfgData.name) .. " " .. getlocal("fightLevel", {skillLevel})
    local nameLabel = GetTTFLabel(nameStr, 22, true)
    nameLabel:setAnchorPoint(ccp(0, 0.5))
    nameLabel:setPosition(ccp(15, nameBg:getContentSize().height / 2))
    nameLabel:setColor(ccc3(254,194,54))
    nameBg:addChild(nameLabel)

    local maxLv = G_addLb(nameBg,ccp(self.bgSize.width - 35,nameBg:getContentSize().height / 2),getlocal("strategyCenter_skill_maxLv",{skillCfgData.maxLv}),G_getLS(22,20),{anchorCcp = ccp(1,0.5),fColor = ccc3(99,138,152)})

    local skillIcon = CCSprite:createWithSpriteFrameName(skillCfgData.icon)
    skillIcon:setAnchorPoint(ccp(0, 1))
    skillIcon:setPosition(ccp(nameBg:getPositionX() + 5, nameBg:getPositionY() - nameBg:getContentSize().height - 15))
    self.bgLayer:addChild(skillIcon)

    local skillDescLbFontSize = G_getLS(19, 17)

    --条件
    local conditionTb = skillCfgData.rule
    self.conditionTb = conditionTb

    local function refreshSkillDesc()
        if self.descTv and tolua.cast(self.descTv, "CCTableView") then
            self.descTv:removeFromParentAndCleanup(true)
            self.descTv = nil
        end
        local curDesc, nextDesc = self.skillCfgData.curLvDes, ""
        if self.conditionTb == 0 then
            nextDesc = getlocal("decorateMax")
        else
            nextDesc = self.skillCfgData.nextLvDes
        end
        local descTb = {{curDesc}, {nextDesc}}
        local descTv = G_LabelTableViewNew(CCSizeMake(self.bgSize.width - G_getW(skillIcon) - 60, G_getH(skillIcon)), descTb, skillDescLbFontSize, kCCTextAlignmentLeft, G_ColorWhite, 5)
        descTv:setAnchorPoint(ccp(0, 0))
        descTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
        descTv:setMaxDisToBottomOrTop(80)
        descTv:setPosition(ccp(G_getPx(skillIcon) + G_getW(skillIcon) + 10, G_getPy(skillIcon) - G_getH(skillIcon)))
        self.bgLayer:addChild(descTv)

        self.descTv = descTv
    end

    local conditionTbSize = SizeOfTable((conditionTb == 0) and {} or conditionTb)
    local isCanUpgrade = true --按钮能否点击

    local conditionBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png", CCRect(15, 15, 2, 2), function()end)
    conditionBg:setContentSize(CCSizeMake(self.bgSize.width - 40, skillIcon:getPositionY() - skillIcon:getContentSize().height - 15 - 90 -10 ))
    conditionBg:setAnchorPoint(ccp(0.5, 1))
    conditionBg:setPosition(ccp(self.bgSize.width / 2, skillIcon:getPositionY() - skillIcon:getContentSize().height - 15 -10 ))
    self.bgLayer:addChild(conditionBg)
    --条件
    local tempTitleLb = GetTTFLabel(getlocal("plane_skill_condition_text"), G_isAsia() == false and 22 or 24, true)
	local conditionTitleBg, conditionTitleLb, conditionTitleLbHeight = G_createNewTitle({getlocal("plane_skill_condition_text"), G_isAsia() == false and 22 or 24, ccc3(254,194,54)}, CCSizeMake(tempTitleLb:getContentSize().width + (G_isAsia() == false and 130 or 100), 0), nil, true, "Helvetica-bold")
    conditionTitleBg:setAnchorPoint(ccp(0.5, 0))
    conditionTitleBg:setPosition(conditionBg:getContentSize().width / 2, conditionBg:getContentSize().height - G_getH(conditionTitleBg))
    conditionBg:addChild(conditionTitleBg)

    descFontSize = G_getLS(22, 20)
    local conditionTvSize = CCSizeMake(conditionBg:getContentSize().width - 20, conditionBg:getContentSize().height - conditionTitleLbHeight - 20)
    local conditionTv = G_createTableView(conditionTvSize, function() return conditionTbSize end, CCSizeMake(conditionTvSize.width, 65), function(cell, cellSize, idx, cellNum)
    	local index = idx + 1
    	local data = self.conditionTb[index]

        local colorTb = {}
        local statePic = "newUI_deldel.png"
        if data.curNum >= data.needNum then
            statePic = "newUI_checkFlag_2.png"
        else
            isCanUpgrade = false
            colorTb = { nil, G_ColorRed, nil }
        end

        -- dump(data, "data ===> ")
        --条件
        if data.pic and data.type then
            local iconW = 50
            local icon, scale = G_getItemIcon(data, 100, true, self.layerNum, function ()
                -- G_showNewPropInfo(self.layerNum + 1, true, true, nil, data, true)
            end)
            scale = iconW / icon:getContentSize().width
            icon:setScale(scale)
            icon:setAnchorPoint(ccp(0, 0.5))
            icon:setPosition(ccp(10, cellSize.height / 2))
            cell:addChild(icon)
            icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)

            local lb, height = G_getRichTextLabel(data.str, colorTb, descFontSize, cellSize.width * 0.5, 
                                        kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop, 2, false)
            lb:setAnchorPoint(ccp(0, 1))
            lb:setPosition(G_getPx(icon) + G_getW(icon, true) + 10, cellSize.height * 0.5 + height * 0.5)
            cell:addChild(lb)

            -- G_addWrapLb(cell, ccp( G_getPx(icon) + G_getW(icon, true) + 10 , cellSize.height / 2), data.str,
            --      G_getLS(24, 20), cellSize.width * 0.5, {anchorCcp = ccp(0, 0.5)})
        else
            local lb, height = G_getRichTextLabel(data.str, colorTb, descFontSize, cellSize.width - 20 - 60, 
                                        kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop, 2, false)
            lb:setAnchorPoint(ccp(0, 1))
            lb:setPosition(10, cellSize.height * 0.5 + height * 0.5)
            cell:addChild(lb)

            -- G_addWrapLb(cell, ccp(10, cellSize.height / 2), data.str, G_getLS(24, 20), cellSize.width - 20 - 60, {anchorCcp = ccp(0, 0.5)})
        end
    	

    	local stateSp = CCSprite:createWithSpriteFrameName(statePic)
    	stateSp:setAnchorPoint(ccp(1, 0.5))
    	stateSp:setPosition(ccp(cellSize.width - 10, cellSize.height / 2))
    	cell:addChild(stateSp)
    	if index < cellNum then
    		local lineSp = LuaCCScale9Sprite:createWithSpriteFrameName("modifiersLine2.png", CCRect(2, 0, 1, 2), function()end)
    		lineSp:setContentSize(CCSizeMake(cellSize.width, lineSp:getContentSize().height))
    		lineSp:setPosition(ccp(cellSize.width / 2, 0))
    		cell:addChild(lineSp)
    	end
    end)
    conditionTv:setTableViewTouchPriority( - (self.layerNum - 1) * 20 - 3)
    conditionTv:setPosition(ccp((conditionBg:getContentSize().width - conditionTvSize.width) / 2, 5))
    conditionBg:addChild(conditionTv)

    local showMaxLevelUI
    self.upgradeBtn, self.upgradeMenu = nil,nil
    local function upgradeHandler()
    	G_showTipsDialog(getlocal("decorateUpSucess"))
        local skillCfgData = strategyCenterVoApi:getExData(skillId, stype)
        self.skillLevel = skillCfgData.curLevel --当前等级
    	nameStr =  getlocal(skillCfgData.name) .. " " .. getlocal("fightLevel", {skillCfgData.curLevel})
    	nameLabel:setString(nameStr)

        self.skillCfgData = skillCfgData

    	if skillCfgData.status == 1 then
    		showMaxLevelUI()
    	else
            local conditionTb = skillCfgData.rule
            self.conditionTb = conditionTb
    		conditionTbSize = SizeOfTable((conditionTb == 0) and {} or conditionTb)
        	isCanUpgrade = true
        	conditionTv:reloadData()
            refreshSkillDesc()
        end
    	if type(upgradeCallback) == "function" then
    		upgradeCallback()
    	end
    	if self.upgradeBtn and tolua.cast(self.upgradeBtn, "CCMenuItem") and self.batchUpgradeBtn and tolua.cast(self.batchUpgradeBtn, "CCMenuItem") then
			self.upgradeBtn:setEnabled(isCanUpgrade)
			self.batchUpgradeBtn:setEnabled(isCanUpgrade)
		end
    end

	local upgradeBtnScale, priority, btnPosY = 1, -(self.layerNum - 1) * 20 - 4, conditionBg:getPositionY() - conditionBg:getContentSize().height - 40

    --使用道具
    local usePropFunc = function(lv1, lv2)
        local costList = strategyCenterVoApi:getExUpNeed(skillId, stype, lv1, lv2)
        if costList and next(costList) then
            for _, vvv in pairs(costList) do
                if vvv.type then
                    local id = tonumber(vvv.id)
                    bagVoApi:useItemNumId(id, vvv.num)
                end
            end
        end
    end

    local sendEventFunc = function()
        eventDispatcher:dispatchEvent("strategy.center.reschange" )
    end

	--升级
	self.upgradeBtn, self.upgradeMenu = G_createBotton(self.bgLayer, ccp(self.bgSize.width * 0.5 - 120, btnPosY), {getlocal("upgradeBuild"), G_getLS(22, 18)}, "newUI_btn5.png", "newUI_btn5.png", "newUI_btn5.png", function ( ... )
        strategyCenterVoApi:expandFunc(skillId, stype, 1, function ( )
            usePropFunc(self.skillLevel + 1, self.skillLevel + 1)
            upgradeHandler()
            sendEventFunc()
        end)
	end, upgradeBtnScale, priority, 5)

	--批量升级  showSkillBatchUpgradeSmallDialog    showNormalExSkillBatchUpgradeSmallDialog
	self.batchUpgradeBtn, self.batchUpgradeMenu = G_createBotton(self.bgLayer, ccp(self.bgSize.width * 0.5 + 120, btnPosY), {getlocal("ltzdz_batch_upgrade"), G_getLS(22, 18)}, "newUI_btn4.png", "newUI_btn4.png", "newUI_btn4.png", function ( ... )
		strategyCenterVoApi:showNormalExSkillBatchUpgradeSmallDialog(skillId, stype, function ( upgradeLv )
			strategyCenterVoApi:expandFunc(skillId, stype, upgradeLv, function()
                usePropFunc(self.skillLevel + 1, self.skillLevel + upgradeLv)
	        	upgradeHandler()
                sendEventFunc()
	        end)
		end, self.layerNum + 1)
	end, upgradeBtnScale, priority, 5)

	if self.upgradeBtn and self.batchUpgradeBtn then
		self.upgradeBtn:setEnabled(isCanUpgrade)
		self.batchUpgradeBtn:setEnabled(isCanUpgrade)
	end

	showMaxLevelUI = function()
    	self.bgSize.height = self.bgSize.height - conditionBg:getPositionY() + 15
    	if self.upgradeMenu and tolua.cast(self.upgradeMenu, "CCMenu") and self.batchUpgradeMenu and tolua.cast(self.batchUpgradeMenu, "CCMenu") then
    		self.upgradeMenu:removeFromParentAndCleanup(true)
	    	self.batchUpgradeMenu:removeFromParentAndCleanup(true)	
    	end
    	self.upgradeBtn, self.upgradeMenu = nil, nil
    	self.batchUpgradeBtn, self.batchUpgradeMenu = nil, nil
    	conditionBg:removeFromParentAndCleanup(true)
    	self.bgLayer:setContentSize(self.bgSize)

        titleBg:setPosition(ccp(self.bgSize.width * 0.5, self.bgSize.height - 23))
    	closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width-12,self.bgSize.height-closeBtnItem:getContentSize().height-10))
    	nameBg:setPosition(ccp(20, self.bgSize.height - 60))
    	skillIcon:setPosition(ccp(nameBg:getPositionX() + 5, nameBg:getPositionY() - nameBg:getContentSize().height - 15))

        refreshSkillDesc()
	end
	if skillCfgData.status == 1 then
		showMaxLevelUI()
    else
        refreshSkillDesc()
	end
end

---------------------------------------------------------------------------
--批量升级弹板
function strategyNormalExCenterSmallDialog:showSkillBatchUpgradeSmallDialog(sid, stype, callback, layerNum)
	local sd = strategyNormalExCenterSmallDialog:new()
    sd:initSkillBatchUpgradeSmallDialog(sid, stype, callback, layerNum)
    return sd
end

function strategyNormalExCenterSmallDialog:initSkillBatchUpgradeSmallDialog(sid, stype, callback, layerNum)
	self.layerNum = layerNum
    self.isUseAmi = true

    -- spriteController:addPlist("public/signIn.plist")
    -- spriteController:addTexture("public/signIn.png")

    local function closeDialog()
	    -- spriteController:removePlist("public/signIn.plist")
    	-- spriteController:removeTexture("public/signIn.png")
    	self:close()
    end

    self.dialogLayer = CCLayer:create()
    
    self.bgSize = CCSizeMake(570,460)

    local contentPosY = 0

    local contentLayer = CCNode:create()
    contentLayer:setContentSize(CCSizeMake(self.bgSize.width, 0))
    contentLayer:setAnchorPoint(Anchor.MiddleCenter)
    contentLayer:setPosition(ccp(self.bgSize.width * 0.5, 0))
    
    contentPosY = contentPosY - 65

    local skillIconSize = 80
    local leftOffsetWidth = 50
    local nameFontWidth = self.bgSize.width - 2 * leftOffsetWidth - skillIconSize - 20
    local nameFontSize = G_getLS(24, 22)
    local titleFontSize = G_getLS(22, 20)
    local fontSize = G_getLS(20, 18)
    local textOffsetY = 10

    local batchData = strategyCenterVoApi:getExBachData(sid, stype)
    -- dump(batchData, "batchData ===> ", 10)
    local maxLv =  batchData.maxLv
    
    local skillIconSp = G_addSp(contentLayer, ccp(leftOffsetWidth + skillIconSize * 0.5, contentPosY - skillIconSize * 0.5), batchData.icon, {anchorCcp = Anchor.MiddleCenter, priority = - (self.layerNum - 1) * 20 - 3})
    skillIconSp:setScale(skillIconSize / G_getW(skillIconSp))

    local nameLb = G_addWrapLb(contentLayer, ccp(0, 0), getlocal(batchData.name), nameFontSize, nameFontWidth, {anchorCcp = Anchor.MiddleLeft})
    G_setP(nameLb, ccp(G_getPx(skillIconSp) + skillIconSize * 0.5 + 15, G_getPy(skillIconSp) + skillIconSize * 0.5 - G_getH(nameLb) * 0.5))

    --当前等级
    local curLvLb = G_addLb(contentLayer, ccp(0, 0), getlocal("fightLevel", { batchData.curLevel }), titleFontSize, {anchorCcp = Anchor.MiddleLeft})
    G_setP(curLvLb, ccp(G_getPx(nameLb), G_getPy(nameLb) - G_getH(nameLb) * 0.5 - G_getH(curLvLb) * 0.5 - textOffsetY))
    --升级箭头
    local arrowSp = G_addSp(contentLayer, ccp(G_getPx(curLvLb) + G_getW(curLvLb) + 5, G_getPy(curLvLb)), "newUI_arrow3.png", {anchorCcp = Anchor.MiddleLeft})
    --等级变化
    local nextLvLb = G_addLb(contentLayer, ccp(G_getPx(arrowSp) + G_getW(arrowSp) + 5, G_getPy(curLvLb)), getlocal("fightLevel", { batchData.curLevel }), titleFontSize, {anchorCcp = Anchor.MiddleLeft, fColor = G_ColorGreen})


    contentPosY = contentPosY - skillIconSize - 20

    local function createPointSp(parent, pos)
        local sp = G_addSp(parent, pos, "signInWordBg2.png" , {scale = 0.4, anchorCcp = ccp(0, 0.5), zorder = 2})
        G_addSp(sp, getCenterPoint(sp), "xlpd_corner.png" , {scale = 1.5, anchorCcp = ccp(0, 0.5)})
        G_addSp(sp, getCenterPoint(sp), "xlpd_corner.png" , {scale = -1.5, anchorCcp = ccp(0, 0.5)})
        return sp
    end

    local costContentHeight = 60
    local costContentLayer = CCNode:create()
    costContentLayer:setAnchorPoint(Anchor.MiddleCenter)
    costContentLayer:setContentSize(CCSizeMake(self.bgSize.width, 0))
    costContentLayer:setPosition(ccp(self.bgSize.width * 0.5, contentPosY))
    contentLayer:addChild(costContentLayer)

    local zorder = 2

    local titleTb = {getlocal("heroUpgradeCost"), titleFontSize, G_ColorWhite}
    local titleLbSize = CCSizeMake(300, 0)
    local titleBg, titleL, subHeight = G_createNewTitle(titleTb, titleLbSize, nil, true)
    titleBg:setPosition(ccp(self.bgSize.width * 0.5, G_getH(costContentLayer) - 35))
    costContentLayer:addChild(titleBg, zorder)

    local prePointSp1 = createPointSp(costContentLayer, ccp(50, G_getPy(titleBg) - 40))

    --升级消耗技能点
    local str = getlocal("strategyCenter_up_use")
    local skillPointLb = G_addWrapLb(costContentLayer, ccp(0, 0), str, fontSize, self.bgSize.width - 180, 
                                {anchorCcp = Anchor.MiddleLeft, zorder = zorder})
    G_setP(skillPointLb, ccp(G_getPx(prePointSp1) + G_getW(prePointSp1, true) + 10, G_getPy(prePointSp1)))

    local tmpLb = GetTTFLabel(str, fontSize)
    local realW = G_getW(tmpLb)
    if realW > G_getW(skillPointLb) then
    	realW = G_getW(skillPointLb)
    end

	self.curLvLb, self.nextLvLb = curLvLb, nextLvLb

	costContentHeight = costContentHeight + G_getH(skillPointLb) + 30

    local createPropFunc = function (lv1, lv2 )
        local node = costContentLayer:getChildByTag(10021)
        if node then node:removeFromParentAndCleanup(true) end

        --创建道具
        local costList = strategyCenterVoApi:getExUpNeed(sid,stype, lv1, lv2)
        local tmpN = CCNode:create()
        costContentLayer:addChild(tmpN)
        tmpN:setTag(10021)
        tmpN:setPositionX(realW )
        tmpN:setPositionY(G_getPy(skillPointLb))

        local posX = 0
        for _, info in ipairs(costList) do
            local icon,iconScale
            icon,iconScale=G_getItemIcon(info,100,true,self.layerNum,function() end)
            icon:setTouchPriority(-(self.layerNum-1)*20-4)
            icon:setAnchorPoint(ccp(0, 0.5))
            icon:setPosition(100, 0)
            tmpN:addChild(icon)
            icon:setScale(0.5)
            posX = posX + G_getW(icon, true) + 2

            local propCostLb = G_addLb(tmpN, ccp(G_getPx(icon) + G_getW(icon, true) + 10, G_getPy(icon)), info.num, fontSize, {anchorCcp = Anchor.MiddleLeft, fColor = G_ColorGreen, zorder = zorder})
            local ownPropLb = G_addLb(tmpN, ccp(G_getPx(propCostLb) + G_getW(propCostLb), G_getPy(propCostLb)), string.format("/%d", info.haveNum), fontSize, {anchorCcp = Anchor.MiddleLeft})

            posX = posX + G_getW(propCostLb) + G_getW(ownPropLb) + 5
        end
    end


	local kuangSp = G_addScale9Sp(costContentLayer, ccp(self.bgSize.width * 0.5, G_getH(costContentLayer)), "newUI_bkg.png", CCRect(15, 15, 2, 2), CCSizeMake(self.bgSize.width - 60, costContentHeight), {childNum = -1,anchorCcp = Anchor.UpperCenter})

	contentPosY = contentPosY - G_getH(kuangSp) - 60

	--提升等级
    str = getlocal("strategyCenter_skillUpgradeLv")
    local upgradeLvTipLb = G_addWrapLb(contentLayer, ccp(0, 60), str, fontSize, self.bgSize.width - 200, {anchorCcp = Anchor.MiddleLeft})

    local tmpLb = GetTTFLabel(str, fontSize)
    local upgradeLvTipLbWidth = G_getW(tmpLb)
    if upgradeLvTipLbWidth > G_getW(upgradeLvTipLb) then
    	upgradeLvTipLbWidth = G_getW(upgradeLvTipLb)
    end
    self.upgradeLvTipLbWidth = upgradeLvTipLbWidth
    self.upgradeLvWidth = 0

	local upgradeLvLb = G_addLb(contentLayer, ccp(0, 0), "0", fontSize, {anchorCcp = Anchor.MiddleLeft, fColor = G_ColorGreen})
	local maxUpgradeLvLb = G_addLb(contentLayer, ccp(0, 0), string.format("/%d", maxLv), fontSize, {anchorCcp = Anchor.MiddleLeft})

	self.upgradeLvTipLb, self.upgradeLvLb, self.maxUpgradeLvLb = upgradeLvTipLb, upgradeLvLb, maxUpgradeLvLb
	self.upgradeLv = 0

	local function refresh(count)
		self.nextLvLb:setString(getlocal("fightLevel", { batchData.curLevel + count}))

        createPropFunc(batchData.curLevel + 1,  batchData.curLevel + count)
		
		self.upgradeLvLb:setString(tostring(count))

		self.upgradeLvWidth = self.upgradeLvTipLbWidth + G_getW(self.upgradeLvLb) + G_getW(self.maxUpgradeLvLb)
		G_setP(self.upgradeLvTipLb, ccp((self.bgSize.width - self.upgradeLvWidth) * 0.5, G_getPy(self.upgradeLvTipLb)))
		G_setP(self.upgradeLvLb, ccp(G_getPx(self.upgradeLvTipLb) + self.upgradeLvTipLbWidth, G_getPy(self.upgradeLvTipLb)))
		G_setP(self.maxUpgradeLvLb, ccp(G_getPx(self.upgradeLvLb) + G_getW(self.upgradeLvLb), G_getPy(self.upgradeLvTipLb)))
    end
    
    local sliderBg = G_addScale9Sp(contentLayer, ccp(self.bgSize.width * 0.5, contentPosY), "newUI_proBkg4.png", CCRect(15, 15, 2, 2), CCSizeMake(self.bgSize.width - leftOffsetWidth, 60), {anchorCcp = Anchor.MiddleCenter, opacity = 0})
    
    --兑换的物品
    local slider, ctrlslider = G_addSlider(sliderBg, ccp(80, G_getH(sliderBg) * 0.5), function (count)

    	self.upgradeLv = count
        refresh(self.upgradeLv)

    end, {anchorCcp = Anchor.MiddleLeft, minValue = 0, maxValue = maxLv, startValue = 0, priority = -(self.layerNum - 1) * 20 - 3, scale = 1})

    contentPosY = contentPosY - G_getH(sliderBg)

    self.upgradeLvTipLb:setPositionY(contentPosY)

    contentPosY = contentPosY - G_getH(self.upgradeLvTipLb) - 35

    refresh(0)

    local btnScale, priority = 1, -(self.layerNum - 1) * 20 - 3
    --升级
 	G_createBotton(contentLayer, ccp(self.bgSize.width * 0.5 + 130, contentPosY), {getlocal("upgradeBuild"), G_getLS(22, 18)}, "newUI_btn4.png", "newUI_btn4.png", "newUI_btn4.png", function ( ... )
 		if self.upgradeLv <= 0 then
 			G_showTipsDialog(getlocal("strategyCenter_skillUpgradeLvNull"))
 			do return end
 		end

 		if callback then
 			callback(self.upgradeLv)
 			closeDialog()
 		end

 	end, btnScale, priority)

 	--取消
 	G_createBotton(contentLayer, ccp(self.bgSize.width * 0.5 - 130, contentPosY), {getlocal("cancel"), G_getLS(22, 18)}, "newUI_btn5.png", "newUI_btn5.png", "newUI_btn5.png", function ( ... )

		closeDialog()

 	end, btnScale, priority)

 	contentPosY = contentPosY - 50

 	self.bgSize = CCSizeMake(self.bgSize.width, math.abs(contentPosY))

    self.bgLayer = G_getNewDialogBg2(self.bgSize, self.layerNum, function ( ... )
    	
    end)
    self.bgLayer:setContentSize(self.bgSize)
    self.bgLayer:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.bgLayer:setIsSallow(true)
    self.bgLayer:setPosition(ccp(G_SW * 0.5, G_SH * 0.5))
    self.dialogLayer:addChild(self.bgLayer, 2)
    local title = G_addWrapLb(self.bgLayer, ccp(G_getW(self.bgLayer) * .5, G_getH(self.bgLayer) - 10), getlocal("ltzdz_batch_upgrade"), fontSize, self.bgSize.width, {lbType = "center", anchorCcp = ccp(0.5,1)})

    contentLayer:setPosition(ccp(self.bgSize.width * 0.5, self.bgSize.height))
    self.bgLayer:addChild(contentLayer)
    self:show()

    
    G_addScale9Sp(self.dialogLayer, getCenterPoint(self.dialogLayer), "BlackBg.png", CCRect(2, 2, 2, 2), Screen.size, {anchorCcp = Anchor.MiddleCenter, callFun = function (...)
        
        closeDialog()
        
    end, opacity = 0.8 * 255, priority = -(self.layerNum - 1) * 20 - 1})

    sceneGame:addChild(self.dialogLayer, self.layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
end

function strategyNormalExCenterSmallDialog:dispose()
	self = nil
end