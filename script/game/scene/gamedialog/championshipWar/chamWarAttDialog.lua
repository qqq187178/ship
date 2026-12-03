--军团锦标赛属性总览小面板
chamWarAttDialog = smallDialog:new()

function chamWarAttDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    G_ap("public/buildSkinUI")
    return nc
end

function chamWarAttDialog:showAttDialog(layerNum,buffDescList,titleStr)
    local sd = chamWarAttDialog:new()
    sd:initAttDialog(layerNum,buffDescList,titleStr)
end

function chamWarAttDialog:initAttDialog(layerNum,buffDescList,titleStr)
    self.isTouch = true
    self.isUseAmi = true
    self.layerNum = layerNum
    
    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setBSwallowsTouches(true)
    local size = CCSizeMake(560, G_VisibleSizeHeight - 500)
    self.bgSize = size

    local function closeFunc()
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end
    local titleStr = titleStr or getlocal("battlebuff_overview")
    local dialogBg = G_getNewDialogBg(size,titleStr,28,nil,layerNum, true,closeFunc)
    self.bgLayer = dialogBg
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)
    self.bgLayer:setTouchPriority(-(layerNum - 1) * 20 - 2)
    
    self:show()
    
    local tvWidth, tvHeight = size.width, size.height - 50 - 30

    local buffDescTb
    if buffDescList then
        buffDescTb = buffDescList
    else
        buffDescTb = championshipWarVoApi:getTotalBuffDescStr(true)
    end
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
    tvBg:setTouchPriority(-(layerNum - 1) * 20 - 2)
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

                -- local desc = buffDescTb[idx + 1]
                -- local sy = cellHeightTb[idx + 1] * 0.5
                -- -- local descLb, lbheight = G_getRichTextLabel(desc[1], nil, fontSize, tvWidth-40, kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter,nil,true)
                -- -- descLb:setAnchorPoint(ccp(0, 0.5))
                -- -- descLb:setPosition(20, 5 + lbheight*0.5)
                -- -- cell:addChild(descLb,3)

                -- local descTb = Split(desc[1], "+")
                -- G_addWrapLb(cell, ccp(G_getLS(60,30), sy), descTb[1], fontSize-2, 360, {anchorCcp=ccp(0,0.5), childNum=3})
                -- G_addLb(cell, ccp(455, sy), "+"..descTb[2], fontSize, {anchorCcp=ccp(0,0.5), childNum=3, fColor=G_ownedColor})
                -- if idx%2==0 then
                --     G_addScale9Sp(cell, ccp(5, sy), "build_skin_ui_sx_bkg.png", CCRect(20,20,2,2), CCSizeMake(tvWidth-10, cellHeightTb[idx + 1]), {anchorCcp=ccp(0,0.5), childNum=1})
                -- end

                local desc = buffDescTb[idx + 1]
                local descLb, lbheight = G_getRichTextLabel(desc[1], nil, fontSize, tvWidth-10, kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop,nil,true)
                descLb:setAnchorPoint(ccp(0, 1))
                descLb:setPosition(5, 5 + lbheight)
                cell:addChild(descLb)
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
    
    local function touchLuaSpr()
        self:close()
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), touchLuaSpr)
    touchDialogBg:setTouchPriority(-(layerNum - 1) * 20 - 1)
    touchDialogBg:setContentSize(G_VisibleSize)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1)
    
    sceneGame:addChild(self.dialogLayer, layerNum)

    self:addForbidSp(self.bgLayer,size,self.layerNum)
    
    self.dialogLayer:setPosition(ccp(0, 0))
end
