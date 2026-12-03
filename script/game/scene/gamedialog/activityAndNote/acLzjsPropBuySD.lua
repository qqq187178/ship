-- 龙舟竞赛 道具购买弹板
acLzjsPropBuySD=newSmallDialog:new()

function acLzjsPropBuySD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.tv = nil
	return nc
end

function acLzjsPropBuySD:initContent()

    -- 一行描述
    local botDescLb = G_addWrapLb(self.bgLayer, ccp(self.dialogWidth/2, 18), getlocal("ac_lzjs_lb_buyNumReset"), G_getLS(20, 18), self.dialogWidth-10, {anchorCcp=ccp(0.5,0),lbType="center",fColor=G_tabTitleColorSelected, childNum=1})

    -- tableView
    local topH = 55
    local tvY = botDescLb:getPositionY() + G_getH(botDescLb) + 5
    local tvH = self.dialogHeight - topH - tvY
    self.showTb = acLzjsVoApi:getAcCfg("shopList") 
	self.cellHight = 125
    self.propCfgList = self:formatPropCfg() -- 活动道具配置信息

    -- tv
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.dialogWidth, tvH), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(ccp(0, tvY))
    self.tv:setMaxDisToBottomOrTop(80)
    self.bgLayer:addChild(self.tv, 1)

    -- 防止点穿
    local touchBlockTop=G_addScale9Sp(self.bgLayer, ccp(0, tvH+tvY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, topH), {anchorCcp=ccp(0,0), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=5})
    local touchBlockBottom=G_addScale9Sp(self.bgLayer, ccp(0, 0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, tvY), {anchorCcp=ccp(0,0), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=5})
end

function acLzjsPropBuySD:formatPropCfg()
    local retTb = {}
    local propList = acLzjsVoApi:getAcCfg("propList") -- 活动道具配置信息
    for k, v in pairs(propList) do
        local propSingle = propList[k]
        local itemInfo = FormatItem(propSingle.prop)[1]
        retTb[itemInfo.key] = v
    end
    return retTb
end

function acLzjsPropBuySD:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
		return #self.showTb
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize = CCSizeMake(self.dialogWidth,self.cellHight)
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local giftIndex = idx + 1
        local giftCfg = acLzjsVoApi:getGiftCfg(giftIndex)
        local propInfo = FormatItem(giftCfg.r)[1]
        local buyLimit, getLimit, curBuyNum = acLzjsVoApi:checkGetBuyLimit(giftIndex)
        local costEach = giftCfg.price
        local ownGemNum = playerVoApi:getGems()

        local maxBuyNum = 0
        if buyLimit then
            maxBuyNum = math.min(buyLimit-curBuyNum, math.floor(ownGemNum/costEach))
        else
            maxBuyNum = math.floor(ownGemNum/costEach)
        end

        -- 背景
        local cellBkg = G_addScale9Sp(cell, ccp(self.dialogWidth/2, self.cellHight), "newUI_bkg6.png", CCRect(15,15,1,1), CCSizeMake(self.dialogWidth-20, self.cellHight-10), {anchorCcp=ccp(0.5, 1), childNum=1})
		
        -- 图标
        local iconX = 10
        local iconW = 80 
        local itemSp, itemScale = G_getItemIcon(propInfo, iconW, true, self.layerNum)
        itemSp:setAnchorPoint(ccp(0, 0.5))
        itemSp:setPosition(ccp(iconX, G_getH(cellBkg)/2))
        itemSp:setTouchPriority(-(self.layerNum-1)*20-3)
        cellBkg:addChild(itemSp,1)

        local numLb = G_addLb(cellBkg, ccp(iconX+iconW-5, G_getH(cellBkg)/2-iconW/2+5), "x"..propInfo.num, 20, {anchorCcp=ccp(1, 0), childNum=2})

        local lbX = iconX+iconW+10
        -- 名字
        local itemNameLb = G_addLb(cellBkg, ccp(lbX, G_getH(cellBkg)-10), propInfo.name, G_getLS(20, 18), {anchorCcp=ccp(0, 1), childNum=1})

        -- 描述
        local decKey = "ac_lzjs_lb_useDesc_"..propInfo.key
        -- 前进距离的配置
        local cfgValue = self.propCfgList[propInfo.key].value

        local descStr = getlocal(decKey, cfgValue)
        local itemDescLb = G_addWrapLb(cellBkg, ccp(lbX, itemNameLb:getPositionY()-G_getH(itemNameLb)-10), descStr, G_getLS(20, 18), 270, {anchorCcp=ccp(0, 1),lbType="left",fColor=G_tabTitleColorSelected, childNum=1})

        -- 购买道具
        local btnX = G_getW(cellBkg) - 70
        local btnY = 40
        if buyLimit == nil then
            btnY = G_getH(cellBkg)/2
        end
        local btnW = 115
        local btnH = 40

        -- 购买按钮
        local function showPropBuy()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            -- 活动最后一个阶段已经结束了
            local stageNum, stageLeftTime, realStageNum, totalStages = acLzjsVoApi:getCurStageNum()
            if realStageNum > totalStages then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("acOver"),30)
                do return end
            end

            local ownGemNum = playerVoApi:getGems()
            if ownGemNum < costEach then -- 不足以购买一个
                local function gotoChargeFun()
                    G_goToDialog("gb",self.layerNum,true)
                    self:close()
                end
                smallDialog:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), gotoChargeFun, getlocal("dialog_title_prompt"), getlocal("ac_xrqd_lab24",{costEach}), nil, self.layerNum + 1)
                do return end
            end

            -- 选择购买数量
            self:selectBuyNum(maxBuyNum, propInfo, costEach, giftIndex)
        end
        local btnBuy = G_addBtn(cellBkg, self.layerNum, ccp(btnX, btnY), " ", "newUI_btn5.png", "newUI_btn5.png", showPropBuy, {anchorCcp=ccp(0.5, 0.5), childNum=1, touchNum = 3})
        btnBuy:setScaleX(btnW/G_getW(btnBuy))
        btnBuy:setScaleY(btnH/G_getH(btnBuy))
        -- 当前限购次数
        if buyLimit ~= nil then
            local buyNumStr = getlocal("ac_nszb_shop_canBuy", {curBuyNum, buyLimit})
            local buyNumLb = G_addLb(cellBkg, ccp(btnX, btnY+40), buyNumStr, G_getLS(20, 18), {anchorCcp=ccp(0.5,0.5), childNum=1})
        end

        if getLimit == true then
            btnBuy:setEnabled(false)
        end

        -- 钻石数量展示
        local gemNode = CCNode:create()
        gemNode:setAnchorPoint(ccp(0.5, 0.5))
        gemNode:setPosition(ccp(btnX, btnY))
        cellBkg:addChild(gemNode, 2)

        local nodeW = 0
        local iconW = 40
        local gemIcon = G_addSp(gemNode, ccp(nodeW, 0), "IconGold.png", {anchorCcp=ccp(0,0.5), childNum=1})
        gemIcon:setScale(iconW/G_getW(gemIcon))
        nodeW = nodeW + iconW

        local gemNumLb = G_addLb(gemNode, ccp(nodeW, 0), "x"..costEach, 20, {anchorCcp=ccp(0,0.5), childNum=1})
        nodeW = nodeW + G_getW(gemNumLb)
        gemNode:setContentSize(CCSizeMake(nodeW,1))

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end

-- 选择购买数量
function acLzjsPropBuySD:selectBuyNum(maxBuyNum, item, eachCost, giftIndex)
    local function selectCallBack(selectNum)
        local totalCost = selectNum*eachCost

        -- 购买回调
        local function buyCallBack()
            if G_checkCanRrefreshAfterRequest(self) == true then
                -- 刷新钻石数量
                playerVoApi:setGems(playerVoApi:getGems()-totalCost)
                
                -- 刷新界面
                self:refreshUI()
            end
        end
        
        -- 确认购买
        local function confirmBuy()
            acLzjsVoApi:buyProp(giftIndex, selectNum, buyCallBack)
        end
        G_checkGem(totalCost,getlocal("acYcy_buyGiftPrompt",{totalCost, selectNum*item.num, item.name}),self.layerNum,confirmBuy)
    end

    local params = {} -- newSmall的基础参数
    params.layerNum = self.layerNum + 1
    params.titleStr = getlocal("tender_select_num_title")
    params.width = 540
    params.height = 430
    params.jpgBg = true

    params.dataTb = {} -- newSmall的特殊处理参数
    params.dataTb.selectCallBack = selectCallBack
    params.dataTb.item = item
    params.dataTb.btn = { pic = "newUI_btn5.png", str = getlocal("buy")}
    params.dataTb.selectMax = maxBuyNum
    params.dataTb.selectMin = params.dataTb.selectMax > 0 and 1 or params.dataTb.selectMax
    G_showSelectNumNewSD(params)
end

function acLzjsPropBuySD:refreshUI()
    if self ~= nil and self.tv ~= nil then
        local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function acLzjsPropBuySD:dispose()
    self.layerNum = nil
	self.cellHight = nil
    if self.bgLayer and tolua.cast(self.bgLayer, "LuaCCScale9Sprite") then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
end
