--飞艇皮肤属性总览小面板
warAirShipSkinAttSD = newSmallDialog:new()

function warAirShipSkinAttSD:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    return nc
end

function warAirShipSkinAttSD:initOtherParams(params)
    if params.ownBuffList then
        self.ownBuffList = params.ownBuffList
    end
end

function warAirShipSkinAttSD:initContent(layerNum,buffDescList,titleStr)
    local size = CCSizeMake(self.dialogWidth, self.dialogHeight)    
    local tvWidth, tvHeight = size.width, size.height - 50 - 30

    local buffDescTb = self.ownBuffList
    local fontSize = 22
    local cellHeightTb = {}
    local cellNum = SizeOfTable(buffDescTb)
    for k, v in pairs(buffDescTb) do
        local descLb, lbheight = G_getRichTextLabel(v[1], nil, fontSize, tvWidth, kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop,nil,true)
        cellHeightTb[k] = lbheight + 20
    end

    local tvBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2), function () end)
    tvBg:setAnchorPoint(ccp(0.5, 0))
    tvBg:setContentSize(CCSizeMake(size.width, tvHeight))
    tvBg:setPosition(size.width / 2, 30)
    tvBg:setIsSallow(false)
    tvBg:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.bgLayer:addChild(tvBg)

    if cellNum == 0 then
        local tipLb = GetTTFLabelWrap(getlocal("championshipWar_no_buff"), 22, CCSize(size.width - 40, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
        tipLb:setColor(G_ColorGray2)
        tipLb:setPosition(ccp(size.width/2, tvBg:getPositionY() + tvHeight/2))
        self.bgLayer:addChild(tipLb)
    else
        local function eventHandler(handler, fn, idx, cel)
            if fn == "numberOfCellsInTableView" then
                return cellNum
            elseif fn == "tableCellSizeForIndex" then
                return CCSizeMake(tvWidth, cellHeightTb[idx + 1])
            elseif fn == "tableCellAtIndex" then
                local cell = CCTableViewCell:new()
                cell:autorelease()

                local desc = buffDescTb[idx + 1]
                local sy = cellHeightTb[idx + 1] * 0.5

                G_addWrapLb(cell, ccp(G_getLS(60,30), sy), desc[1], fontSize-2, 360, {anchorCcp=ccp(0,0.5), childNum=3})
                G_addLb(cell, ccp(455, sy), desc[2], fontSize, {anchorCcp=ccp(0,0.5), childNum=3, fColor=G_ownedColor})
                
                if idx%2==0 then
                    G_addScale9Sp(cell, ccp(5, sy), "build_skin_ui_sx_bkg.png", CCRect(20,20,2,2), CCSizeMake(tvWidth-10, cellHeightTb[idx + 1]), {anchorCcp=ccp(0,0.5), childNum=1})
                end

                return cell
            elseif fn == "ccTouchBegan" then
                return true
            elseif fn == "ccTouchMoved" then
            elseif fn == "ccTouchEnded" then
            end
        end
        local hd = LuaEventHandler:createHandler(eventHandler)
        self.refreshData.tableView = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(tvWidth, tvHeight), nil)
        self.refreshData.tableView:setPosition((size.width - tvWidth) / 2, tvBg:getPositionY())
        self.refreshData.tableView:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
        self.refreshData.tableView:setMaxDisToBottomOrTop(120)
        self.bgLayer:addChild(self.refreshData.tableView)
    end
end
