acBzldBuyPropSD=newSmallDialog:new()

function acBzldBuyPropSD:new()
	local nc = {}
    setmetatable(nc, self)
    self.__index = self

    nc.dialogHeight = 780
    nc.dialogWidth = 571
    nc.buyList = {}  -- 购买列表数据

	return nc
end

function acBzldBuyPropSD:initContent()
    self.vo = acBzldVoApi:getAcVo()

    self.addTableViewForbidSp = true -- 增加屏蔽层
    self.tvForbidCfg = { {self.dialogHeight - 73, 5}, 8}

    -- 获取购买列表数据
    self.buyList = acBzldVoApi:getBuylist()

    -- 初始化底部提示文字
    self:initBottomTips()

    -- 初始化列表
    self:initTableView()
end

-- 初始化底部提示文字
function acBzldBuyPropSD:initBottomTips()
   
end

-- 初始化列表
function acBzldBuyPropSD:initTableView()
    local function callBack(handler, fn, idx, cel)
        if fn == "numberOfCellsInTableView" then
            return SizeOfTable(self.buyList)
        elseif fn == "tableCellSizeForIndex" then
            return CCSizeMake(self.dialogWidth - 20, 140)
        elseif fn == "tableCellAtIndex" then
            local cell = CCTableViewCell:new()
            cell:autorelease()

            local cellData = self.buyList[idx + 1]
            if cellData then
                self:initCell(cell, cellData, idx)
            end

            return cell
        elseif fn == "ccTouchBegan" then
            return true
        elseif fn == "ccTouchMoved" then
        elseif fn == "ccTouchEnded" then
        end
    end

    local tvH = self.dialogHeight - 83 - 10  -- 减去底部提示文字高度
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.dialogWidth - 20, tvH), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setPosition(ccp(10, 40))
    self.tv:setMaxDisToBottomOrTop(80)
    self.bgLayer:addChild(self.tv)
end

-- 初始化单元格
function acBzldBuyPropSD:initCell(cell, cellData, idx)
    local cellW = self.dialogWidth - 20
    local cellH = 140

    -- 背景
    -- local cellBg = LuaCCScale9Sprite:createWithSpriteFrameName("rankKuang.png", CCRect(15, 15, 2, 2), function() end)
    -- cellBg:setContentSize(CCSizeMake(cellW - 10, cellH - 5))
    -- cellBg:setAnchorPoint(ccp(0.5, 0.5))
    -- cellBg:setPosition(ccp(cellW / 2, cellH / 2))
    -- cell:addChild(cellBg)

    local cellBg = G_addSp(cell,ccp(cellW / 2, cellH / 2),"ac_bzld_buy_cell.png",{anchorCcp = ccp(0.5, 0.5)})

    local bgW, bgH = cellBg:getContentSize().width, cellBg:getContentSize().height

    -- 左侧：标题和道具图标
    local leftX = 15

    -- 标题文字（能量块 / 扫描1次）
    local titleStr = getlocal("ac_bzld_nlk")
   

    local titleLb = G_addLb(cellBg, ccp(leftX, bgH - 15), titleStr, G_getLS(20, 18), {
        anchorCcp = ccp(0, 0.5),
        -- fColor = G_ColorYellowPro
    })

    -- 道具图标
    local reward = FormatItem(cellData.reward, nil, true)[1]
    if reward then
        local iconSize = 80
        G_addItem(cellBg, self.layerNum, ccp(leftX + 5, bgH / 2 - 15), iconSize, reward, {
            isShowNum = true,
            touchNum = 5,
            anchorCcp = ccp(0, 0.5)
        })
    end

    -- 右侧：价格和按钮
    local rightCenterX = leftX + 218 + (bgW - leftX - 100) / 2  -- 右侧区域中心点

    -- 状态1：可购买 - 按钮在中间，金币在顶部，限购在底部
    if cellData.state == 1 then
        local btnFunc = function()
            self:onBuyClick(cellData)
        end

        local btnScale = 0.7
        local btnY = bgH / 2 - 15 -- 按钮在中间
        local btn = G_addBtn(cellBg, self.layerNum, ccp(rightCenterX, btnY), cellData.btnStr, cellData.btnPic, cellData.btnPic, btnFunc, {
            anchorCcp = ccp(0.5, 0.5),
            scale = btnScale,
            fsize = G_getLS(22, 18) / btnScale,
            touchNum = 5
        })
        btn:setEnabled(cellData.btnEnabled)

        local btnH = btn:getContentSize().height * btnScale

        -- 金币和价格在按钮顶部
        local priceY = btnY + btnH / 2 + 20

        -- 价格文字
        local priceColor = cellData.gemsEnough and G_ColorWhite or G_ColorRed
        local priceLb = GetTTFLabel(cellData.bc, G_getLS(22, 20))
        priceLb:setColor(priceColor)
        priceLb:setAnchorPoint(ccp(0, 0.5))
        priceLb:setPosition(ccp(rightCenterX + 20, priceY - 5))
        cellBg:addChild(priceLb)

        -- 金币图标
        local gemIcon = CCSprite:createWithSpriteFrameName("IconGold.png")
        gemIcon:setAnchorPoint(ccp(1, 0.5))
        gemIcon:setPosition(ccp(rightCenterX + 15, priceY - 5))
        gemIcon:setScale(0.8)
        cellBg:addChild(gemIcon)

        -- 限购文字在按钮底部
        local limitY = btnY - btnH / 2 - 15
        local limitStr = getlocal("ac_dlft_lb_giftBuyLimit", {cellData.buyNum, cellData.bl})
        local limitLb = G_addLb(cellBg, ccp(rightCenterX, limitY), limitStr, G_getLS(18, 16), {
            anchorCcp = ccp(0.5, 0.5),
            fColor = ccc3(249,169,98)
        })
    end

    -- 状态2：已售罄 - 文字在中间
    if cellData.state == 2 then
        local soldOutStr = getlocal("soldOut")
        local soldOutLb = G_addLb(cellBg, ccp(rightCenterX, bgH / 2), soldOutStr, G_getLS(22, 20), {
            anchorCcp = ccp(0.5, 0.5),
            fColor = G_ColorRed
        })
    end

    -- 状态3：等级不足 - 文字在中间
    if cellData.state == 3 then
        local lockStr = getlocal("c_bzld_buy_tips", {cellData.lv})
        local lockLb = G_addLb(cellBg, ccp(bgW - 25, bgH / 2), lockStr, G_getLS(20, 18), {
            anchorCcp = ccp(1, 0.5),
            fColor = G_ColorYellowPro
        })
    end
end

-- 购买按钮点击事件
function acBzldBuyPropSD:onBuyClick(cellData)
    if G_checkClickEnable() == false then
        return
    end
    base.setWaitTime = G_getCurDeviceMillTime()

    -- 状态判断
    if cellData.state == 2 then
        -- 已售罄
        G_showTipsDialog(getlocal("soldOut"))
        return
    elseif cellData.state == 3 then
        -- 等级不足
        G_showTipsDialog(getlocal("activity_equipSearch_need_level", {cellData.lv}))
        return
    end

    -- 状态1：可购买
    self:showBuyDialog(cellData)
end

-- 显示购买弹窗
function acBzldBuyPropSD:showBuyDialog(cellData)
    local radarCfg = self.vo.acCfg.radarList[cellData.index]
    local onePrice = radarCfg.bc  -- 单价
    local maxBuyNum = cellData.leftNum  -- 剩余可购买次数
    local playerGems = playerVoApi:getGems()  -- 玩家金币
    local canBuyNum = math.floor(playerGems / onePrice)  -- 金币能买的数量

    -- 跳转充值的回调
    local function gotoPayHandler()
        G_goToDialog("gb", self.layerNum + 1, true)
        self:close()
    end

    -- 金币不足，弹窗提示
    if canBuyNum == 0 then
        smallDialog:showSureAndCancle(
            "PanelHeaderPopup.png",
            CCSizeMake(500, 400),
            CCRect(0, 0, 400, 350),
            CCRect(168, 86, 10, 10),
            gotoPayHandler,
            getlocal("dialog_title_prompt"),
            getlocal("alliance_createAllianceNoGem"),
            nil,
            self.layerNum + 1,
            nil,
            nil,
            nil,
            getlocal("confirm"),
            getlocal("cancel")
        )
        return
    end

    -- 计算最大可购买数量
    local maxNum = math.min(maxBuyNum, canBuyNum)

    if maxNum <= 0 then
        G_showTipsDialog(getlocal("activity_xjlb_buyLimit"))  -- "已达购买上限"
        return
    end

    -- 购买确认回调
    local function confirmFunc(selectNum)
        local function callback(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.bzld then
                if G_checkCanRrefreshAfterRequest(self, {layerType = "CCLayer"}) == true then
                    -- 更新活动数据
                    acBzldVoApi:updateData(sData.data.bzld)

                   -- 显示奖励
                    if sData.data.bzld.reward then
                        FormatItem2(sData.data.bzld.reward, true, true)
                    end

                    -- 扣除金币
                    -- playerVoApi:setGems(playerVoApi:getGems() - selectNum * onePrice)

                    -- 刷新列表
                    self:refreshList()
                end
            end
        end
        socketHelper:bzld_buy(selectNum,cellData.lv,callback)
    end

    -- 显示选择数量弹窗
    local params = {}
    params.layerNum = self.layerNum + 1
    params.titleStr = getlocal("buy")
    params.width = 540
    params.height = 500
    params.jpgBg = true

    params.dataTb = {}
    params.dataTb.selectCallBack = confirmFunc

    -- 奖励道具
    local reward = FormatItem(cellData.reward, nil, true)[1]
    params.dataTb.item = reward

    params.dataTb.btn = {pic = "newUI_btn4.png", str = getlocal("buy")}
    params.dataTb.selectMax = maxNum
    params.dataTb.selectMin = maxNum > 0 and 1 or maxNum

    -- 消耗金币
    params.dataTb.costItem = FormatItem({u = {{gems = onePrice, index = 1}}})[1]
    params.dataTb.costItem.scale=0.4
    G_showSelectNumNewSD(params)
end

-- 刷新列表
function acBzldBuyPropSD:refreshList()
    if self.tv then
        self.buyList = acBzldVoApi:getBuylist()
        local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function acBzldBuyPropSD:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
	end
end
