-- 协同指挥 选择将领魂魄弹板
CoordinationSelectSoulNumSD=newSmallDialog:new()

function CoordinationSelectSoulNumSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	nc.itemOwnNumTb = {}
    nc.lbNum = {}

	return nc
end

function CoordinationSelectSoulNumSD:initContent()
	-- 一行描述
	local descLb = G_addWrapLb(self.bgLayer, ccp(self.dialogWidth/2, self.dialogHeight-50), getlocal("coordination_lb_selectSoulDesc"), G_getLS(20,16), self.dialogWidth-20,{anchorCcp=ccp(0.5,1),lbType="center",fColor=G_tabTitleColorSelected})

    local allCenterCfg = coordinationCommandVoApi:getCenterCfg()
    self.allCenterCfg = allCenterCfg
    self.maxCenterLv = SizeOfTable(allCenterCfg)

	-- 可供消耗的将领魂魄数据
	local soulTb = coordinationCommandVoApi:getSoulCostTb()
	local propTb = coordinationCommandVoApi:getPropCostTb()
    for k1, v1 in pairs(soulTb) do
        table.insert(self.itemOwnNumTb, v1)
    end

    for k2, v2 in pairs(propTb) do
        table.insert(self.itemOwnNumTb, v2)
    end

    local itemCostTb=G_clone(self.itemOwnNumTb)
    for k, v in pairs(itemCostTb) do
        v.costNum = 0
    end
    self.itemCostTb = itemCostTb

	local tvY = 120
	local tvHeight = descLb:getPositionY() - G_getH(descLb) - 5 - tvY
	
	local function callBack(...)
		return self:eventHandler(...)
	end
	local hd= LuaEventHandler:createHandler(callBack)
	self.costTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.dialogWidth,tvHeight),nil)
	self.costTv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
	self.costTv:setPosition(ccp(0, tvY))
	self.bgLayer:addChild(self.costTv)
	self.costTv:setMaxDisToBottomOrTop(120)

    self.expDescLb=G_addWrapLb(self.bgLayer, ccp(self.dialogWidth/2, 80), " ", G_getLS(20,16), self.dialogWidth-20,{anchorCcp=ccp(0.5, 0),lbType="center",fColor=G_tabTitleColorSelected})

    -- 升级按钮
	local function confirmUpgrade()
		if G_checkClickEnable()==false then
			do
				return
			end
		else
			base.setWaitTime=G_getCurDeviceMillTime()
		end
		PlayEffect(audioCfg.mouseClick)

        -- 判断是不是到等级上限了
        local centerLvCfg = coordinationCommandVoApi:getCenterCfg()
        local maxLv = #centerLvCfg

        local addExp, param_soul, param_prop = self:getCurCostInfo()
        if addExp <= 0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("coordination_tips_noCost"),30)
            do return end
        end

		local function reqCallFunc()
			if G_checkCanRrefreshAfterRequest(self) == true then
                if self.closeCallBack then
                    self.closeCallBack()
                end

                self:refreshTv()

                -- 达到最大等级或者达到当前等级上限
                local curLv = coordinationCommandVoApi:getCenterLv()
                local reachMax = (curLv >= self.maxCenterLv)

                local curTotalStarNum = coordinationCommandVoApi:getTotalStarNum()
                local nextLv = math.min(maxLv, curLv + 1)
                local nextMainLvCfg = centerLvCfg[nextLv]

                if reachMax == true or (curTotalStarNum < nextMainLvCfg.needStatueStars) then
                    self:close()
                end
			end
		end
        coordinationCommandVoApi:costSoul(param_soul, param_prop, reqCallFunc)
	end
	local sureBtn = G_addBtn(self.bgLayer, self.layerNum, ccp(self.dialogWidth/2, 20), getlocal("confirm"), "newUI_btn5.png", "newUI_btn5.png", confirmUpgrade, {childNum=1, touchNum=7, anchorCcp=ccp(0.5, 0)})
    self.sureBtn = sureBtn

    -- 防止点穿
    local touchBlockTop=G_addScale9Sp(self.bgLayer, ccp(0, tvHeight+tvY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0,0), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=6})
    local touchBlockBottom=G_addScale9Sp(self.bgLayer, ccp(0, tvY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0,1), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=6})
end

function CoordinationSelectSoulNumSD:eventHandler(handler,fn,idx,cel)
    local cellH = 110
    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(self.itemOwnNumTb)
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize=CCSizeMake(self.dialogWidth,110)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local dataIndex = idx+1
        local costInfo = self.itemOwnNumTb[dataIndex]
        local iconSize = 70
        local iconX = 45
        
        local capInSet = CCRect(10, 9, 1, 1);
        local function cellClick(hd,fn,idx)
        end
        local backSprite = G_addScale9Sp(cell, ccp(self.dialogWidth/2, cellH), "newUI_bkg9.png", CCRect(9,9,2,2), CCSizeMake(self.dialogWidth-10,cellH-5), {anchorCcp=ccp(0.5, 1), chilNum=1, callFun=cellClick, touchNum=2, layerNum=self.layerNum, tag=1000+idx})
        local iconY = G_getH(backSprite)/2

        -- 图标
        local itemInfo = {}
        if costInfo.isSoul == true then -- 魂魄
            itemInfo["h"] = {}
            itemInfo["h"][costInfo.costId] = 1
            iconY = G_getH(backSprite)-5-(iconSize/2)
            -- 是否满星
            local starDesc = getlocal("coordination_lb_notFullStar")
            local fontColor = G_subTitleColor
            if costInfo.isFullStar == true then
                starDesc = getlocal("coordination_lb_fullStar")
                fontColor = ccc3(254, 246, 206)
            end
            G_addWrapLb(backSprite, ccp(iconX, iconY-iconSize/2-2), starDesc, G_getLS(18,16), 70,{anchorCcp=ccp(0.5, 1),lbType="center",fColor=fontColor})
        else -- 道具
            itemInfo["p"] = {}
            itemInfo["p"][costInfo.costId] = 1
        end
        local itemData = FormatItem(itemInfo)[1]
        local itemSp = G_getItemIcon(itemData, iconSize,false,self.layerNum)
        itemSp:setAnchorPoint(ccp(0.5,0.5))
        itemSp:setPosition(ccp(iconX, iconY))
        backSprite:addChild(itemSp,1)

        local nameLbY = G_getH(backSprite) - 25
        local nameLbX = iconX+iconSize/2 + 10
        -- 名字
        local nameLb = G_addLb(backSprite, ccp(nameLbX, nameLbY), itemData.name, G_getLS(20, 18), {anchorCcp=ccp(0,0.5)})
        
        -- 增加的经验值
        local addExpLb = G_addLb(backSprite, ccp(nameLb:getPositionX() + G_getW(nameLb) + 10, nameLbY), getlocal("coordination_lb_addExpLb", {costInfo.addExpNum}), G_getLS(20, 18), {anchorCcp=ccp(0,0.5), fColor=G_ColorGreenNew})
       
        --滑动条
        local slider
        local function sliderTouch(handler,object)
            local count = math.floor(object:getValue())
            if self.itemCostTb[dataIndex] then
                self.itemCostTb[dataIndex]["costNum"]=count     
            end
            self.needRefresh = true  
            if self.lbNum[dataIndex] then
                self.lbNum[dataIndex]:setString(count.."/"..costInfo.ownNum)
            end
            self:tick()

            -- local curAdd = self:getCurCostInfo() -- 当前已经选中的可以加的经验值
            -- local curExp = coordinationCommandVoApi:getTotalExp() -- 当前已经加上的经验值
            -- local maxLvCfg = self.allCenterCfg[self.maxCenterLv]
            -- local maxNeed = maxLvCfg.exp - curExp -- 升级到最大等级需要的最少的经验

            -- if curAdd > maxNeed then
            -- else
            --     if self.itemCostTb[dataIndex] then
            --         self.itemCostTb[dataIndex]["costNum"]=count     
            --     end
            --     self.needRefresh = true  
            --     if self.lbNum[dataIndex] then
            --         self.lbNum[dataIndex]:setString(count.."/"..costInfo.ownNum)
            --     end
            --     self:tick()
            -- end
        end

        local spBg =CCSprite:createWithSpriteFrameName("coordination_proBg.png")
        local spPr =CCSprite:createWithSpriteFrameName("coordination_pro.png")
        local spPr1 =CCSprite:createWithSpriteFrameName("newUI_pro3.png")
        slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch)
        slider:setTouchPriority(-(self.layerNum-1)*20-3)
        slider:setIsSallow(true)
        
        slider:setMinimumValue(0)
        
        slider:setMaximumValue(self.itemOwnNumTb[dataIndex].ownNum)
        
        -- slider:setValue(self.itemOwnNumTb[dataIndex].ownNum)
        slider:setValue(0)
        slider:setPosition(ccp(260, 30))
        backSprite:addChild(slider)

        local function resetSliderValue(valueNum, isAdd)
            if valueNum and valueNum >= 0 and valueNum <= self.itemOwnNumTb[dataIndex].ownNum then
                slider:setValue(valueNum)
                if self.itemCostTb[dataIndex] then
                    self.itemCostTb[dataIndex]["costNum"]=valueNum
                end
                self.needRefresh = true
            end
            -- local curAdd = self:getCurCostInfo() -- 当前已经选中的可以加的经验值
            -- local curExp = coordinationCommandVoApi:getTotalExp() -- 当前已经加上的经验值
            -- local maxLvCfg = self.allCenterCfg[self.maxCenterLv]
            -- local maxNeed = maxLvCfg.exp - curExp -- 升级到最大等级需要的最少的经验

            -- if valueNum and valueNum >= 0 and valueNum <= self.itemOwnNumTb[dataIndex].ownNum then
            --     if curAdd > maxNeed and isAdd == true then
            --     else
            --         slider:setValue(valueNum)
            --         if self.itemCostTb[dataIndex] then
            --             self.itemCostTb[dataIndex]["costNum"]=valueNum
            --         end
            --         self.needRefresh = true
            --     end
            -- end
        end

        local function touchNumBg(object,name,tag)
            if self.itemCostTb[dataIndex] and self.itemCostTb[dataIndex].ownNum then
                local numLen = string.len(self.itemCostTb[dataIndex].ownNum)
                smallDialog:showSetNumDialog("aD_smallBg.png", CCSizeMake(550,400),CCRect(134, 100, 2, 1),true,self.layerNum+1,numLen,resetSliderValue,getlocal("yh_inputNum_title"),getlocal("tactical_input_title"))
            end
        end

        local numBg = LuaCCSprite:createWithSpriteFrameName("newUI_numBkg.png",touchNumBg)
        numBg:setAnchorPoint(ccp(0.5, 1))
        numBg:setTouchPriority(-(self.layerNum-1)*20-3)
        numBg:setPosition(G_getW(backSprite)-60, G_getH(backSprite)-10)
        backSprite:addChild(numBg)

        self.lbNum[dataIndex]=GetTTFLabel((0).."/"..self.itemOwnNumTb[dataIndex].ownNum,18)
        self.lbNum[dataIndex]:setPosition(getCenterPoint(numBg))
        self.lbNum[dataIndex]:setAnchorPoint(ccp(0.5,0.5));
        numBg:addChild(self.lbNum[dataIndex],2)

        local function addOne()
            if self.itemCostTb[dataIndex] and self.itemCostTb[dataIndex]["costNum"] then
                resetSliderValue(self.itemCostTb[dataIndex]["costNum"]+1, true)
            end
        end
       local function minOne()
            if self.itemCostTb[dataIndex] and self.itemCostTb[dataIndex]["costNum"] then
                resetSliderValue(self.itemCostTb[dataIndex]["costNum"]-1)
            end
        end
        G_addBtn(slider, self.layerNum, ccp(slider:getContentSize().width+20,slider:getContentSize().height/2), "", "newUI_plusBtn.png", "newUI_plusBtn.png", addOne, {anchorCcp=ccp(0,0.5), touchNum=4})
        G_addBtn(slider, self.layerNum, ccp(-15,slider:getContentSize().height/2), "", "newUI_minBtn.png", "newUI_minBtn.png", minOne, {anchorCcp=ccp(1,0.5), touchNum=4})
        local function setMax()
            resetSliderValue(self.itemOwnNumTb[dataIndex].ownNum)
        end
        local maxBtn = G_addBtn(backSprite, self.layerNum, ccp(numBg:getPositionX(),15), getlocal("prop_use_max_num"), "newUI_btn4.png", "newUI_btn4.png", setMax, {anchorCcp=ccp(0.5, 0),scale=0.6, touchNum=4, lbTag=11, fsize=G_getLS(20,18)})
        local maxLb = maxBtn:getChildByTag(11)
        if maxLb and tolua.cast(maxLb,"CCLabelTTF") then
            maxLb:setScale(1/0.6)
        end

        return cell
   elseif fn=="ccTouchBegan" then
       self.isMoved=false
       return true
   elseif fn=="ccTouchMoved" then
       self.isMoved=true
   elseif fn=="ccTouchEnded"  then
       
   end
end

function CoordinationSelectSoulNumSD:refreshTv()
    if self and self.costTv then
        self.itemOwnNumTb = {}

        local soulTb = coordinationCommandVoApi:getSoulCostTb()
        local propTb = coordinationCommandVoApi:getPropCostTb()
        for k1, v1 in pairs(soulTb) do
            table.insert(self.itemOwnNumTb, v1)
        end
    
        for k2, v2 in pairs(propTb) do
            table.insert(self.itemOwnNumTb, v2)
        end
    
        local itemCostTb=G_clone(self.itemOwnNumTb)
        for k, v in pairs(itemCostTb) do
            v.costNum = 0
        end
        self.itemCostTb = itemCostTb

        self.costTv:reloadData()
    end
end

function CoordinationSelectSoulNumSD:refreshDescInfo()
    if self.expDescLb and tolua.cast(self.expDescLb, "CCLabelTTF") then
        self.sureBtn:setEnabled(true)
        -- 当前已经累计的经验值
        local curExp = coordinationCommandVoApi:getTotalExp()
        -- 当前等级
        local curLv = coordinationCommandVoApi:getCenterLv()
        local reachMax = (curLv >= self.maxCenterLv)
        local nextLv = math.min(curLv+1, self.maxCenterLv)
        local nextLv2 = math.min(curLv+2, self.maxCenterLv)
        local nextLvCfg = self.allCenterCfg[nextLv]
        local nextLv2Cfg = self.allCenterCfg[nextLv2]
        -- 升到下一级所需要的经验值
        local needExp = math.max(0, nextLvCfg.exp - curExp)

        local maxLvCfg = self.allCenterCfg[self.maxCenterLv]
        local maxNeed = maxLvCfg.exp - curExp -- 升级到最大等级需要的最少的经验

        -- 即将消耗的经验值
        local addExpCount = self:getCurCostInfo()
        local descStr = ""
        if addExpCount == 0 then
        elseif needExp >= addExpCount then
            descStr = getlocal("coordination_lb_addExp1", {addExpCount})
        else -- 超出所需经验
            if reachMax == true then
                descStr = getlocal("coordination_lb_addExp3", {addExpCount, addExpCount-needExp})
                self.sureBtn:setEnabled(false)
            -- elseif addExpCount + curExp >= nextLv2Cfg.exp then
            --     descStr = getlocal("coordination_lb_addExp4", {addExpCount, addExpCount-needExp})
            --     self.sureBtn:setEnabled(false)
            else
                descStr = getlocal("coordination_lb_addExp2", {addExpCount, addExpCount-needExp})
                if addExpCount > maxNeed then
                    local leftExp = addExpCount - maxNeed

                    local minAddExp
                    for k, v in pairs(self.itemCostTb) do
                        if v.costNum > 0 then
                            if minAddExp == nil then
                                minAddExp = v.addExpNum
                            elseif v.addExpNum < minAddExp then
                                minAddExp = v.addExpNum
                            end
                        end
                    end
                    if minAddExp and math.floor(leftExp/minAddExp) > 0 then
                        self.sureBtn:setEnabled(false)
                    end
                end
            end
        end
        self.expDescLb:setString(descStr)
    end
end

function CoordinationSelectSoulNumSD:getCurCostInfo()
    local addExp = 0
    local param_soul={}
    local param_prop={}
    for k, v in pairs(self.itemCostTb) do
        local addExpNum = v.addExpNum
        local costNum = v.costNum
        local isSoul = v.isSoul
        local costItemId = v.costId
        if costNum > 0 then
            addExp = addExp + (costNum*addExpNum)
            if isSoul == true then
                param_soul[costItemId] = costNum
            else
                param_prop[costItemId] = costNum
            end
        end
    end
    return addExp, param_soul, param_prop
end

function CoordinationSelectSoulNumSD:tick()
    if self.needRefresh == true then
        self:refreshDescInfo()
        self.needRefresh = false
    end
end