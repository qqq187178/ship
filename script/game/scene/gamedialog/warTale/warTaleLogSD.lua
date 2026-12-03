-- 抽奖记录
warTaleLogSD=newSmallDialog:new()

function warTaleLogSD:new()
    local nc={
        tabIdx = 1,
    }
    setmetatable(nc,self)
    self.__index=self
    return nc
end

function warTaleLogSD:disposeOther() 
end

function warTaleLogSD:initContent()
    self.bgLayer:setOpacity(0)
    self.closeBtnItem:setPosition(9999,9999)

    -- 背景图
    local bgSp = G_addSp_noPlist(self.bgLayer, "public/warTale/warTale_sdBg_M.png", ccp(self.dialogWidth/2,self.dialogHeight/2), {anchorCcp=ccp(0.5, 0.5), childNum=1})
    local bgH = G_getH(bgSp)
    self.bgSprite = bgSp
    self.bgH = bgH
    self.bgW = G_getW(bgSp)
    -- 关闭按钮
    local function closeFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:closeNew()
    end
    G_addBtn(bgSp, self.layerNum, ccp(516, bgH), "", "warTale_btnClose.png", "warTale_btnClose.png", closeFunc, {anchorCcp=ccp(0.5,0),childNum=1,touchNum=9})
    -- 标题
    self.titleLb:setVisible(false)
    local titleBg = G_addSp(bgSp, ccp(self.bgW/2, bgH-40), "warTale_sdTitleBg.png", {childNum=2,anchorCcp=ccp(0.5, 1)})
    G_addLb(titleBg, getCenterPoint(titleBg), self.titleStr, G_getLS(20,18), {anchorCcp = ccp(0.5, 0.5)})

    -- 确定按钮
    local btnY = 50
    local btnConfirm = G_addBtn(self.bgSprite, self.layerNum, ccp(self.bgW/2, 50), getlocal("confirm"), "warTale_btn_lottery.png", "warTale_btn_lottery.png", closeFunc, {anchorCcp=ccp(0.5,0),childNum=1,touchNum=9})

    -- tv
    local tvY = 115
    local tvH = self.bgH - tvY - 85
    local cellH = 150
	local function getLenFun()
        return #self.dataTb.logData
    end
	local isMoved
	local function callFun(cell,idx,cellH)
		self:tvHandler(cell,idx,cellH)
	end
	local function callFun2(isMoved)
		isMoved = isMoved
	end
	self.tv = G_addTv2(self.bgSprite, ccp(0, tvY), self.layerNum, CCSizeMake(self.bgW,tvH), callFun, callFun2, cellH, nil, {childNum=3,touchNum=5,getLenFun=getLenFun})

    -- 防止点穿
    local touchBlockTop=G_addScale9Sp(self.bgSprite, ccp(0, self.bgH - 85), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.bgW, G_SH), {anchorCcp=ccp(0,0), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=8})
    local touchBlockBottom=G_addScale9Sp(self.bgSprite, ccp(0, tvY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.bgW, G_SH), {anchorCcp=ccp(0,1), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=8})
end

function warTaleLogSD:tvHandler(cell,idx,cellH)
    local data = self.dataTb.logData[idx+1]
    local cellBg = G_addScale9Sp(cell, ccp(self.bgW/2, cellH), "warTale_activeBg.png", CCRect(105,30,2,2), CCSizeMake(460, cellH-5), {anchorCcp=ccp(0.5, 1),childNum=1})

    local timeLb = G_addLb(cellBg, ccp(5,G_getH(cellBg)-17), G_getDataTimeStr(data[3]), G_getLS(20, 18), {childNum=4,anchorCcp = ccp(0, 0.5)})
    G_addLb(cellBg, ccp(timeLb:getPositionX()+G_getW(timeLb)+15, timeLb:getPositionY()), getlocal("warTale_Dbtn_lb1",{data[2]}), G_getLS(20, 18), {childNum=4,anchorCcp = ccp(0, 0.5)})
    G_addLb(cellBg, ccp(10, G_getH(cellBg)-52), getlocal("huode"), G_getLS(20, 18), {childNum=4,anchorCcp = ccp(0, 0.5),fColor=G_ColorBlack})

    local startX = 53
    local rewards = {}
    local rNum = 0
    for k, v in pairs(data[1]) do
        for kk, vv in pairs(FormatItem(v)) do
            table.insert(rewards, vv)
            rNum = rNum + 1
        end
    end


    local rewardTv
    local function initRewards(parent, beginX)
        if rewards then
            local iconSize = 75
            local spaceW = 5
            for k, item in pairs(rewards) do
                if item then
                    -- 检查tableview是否滑动
                    local icon = G_getItemIcon(item,iconSize,true,self.layerNum)
                    if icon then
                        local iconX = beginX + iconSize/2 + (k - 1) * (iconSize + spaceW)
                        local iconY = 10
                        icon:setPosition(iconX, iconY)
                        icon:setAnchorPoint(ccp(0.5, 0))
                        icon:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
                        icon:setIsSallow(false)
                        parent:addChild(icon, 1)

                        local itemNum = G_addLb(parent, ccp(iconX+iconSize/2-5, iconY+5), "x"..item.num, G_getLS(20, 18), {childNum=2,anchorCcp = ccp(1, 0)})
                        local numBg = G_addScale9Sp(itemNum, getCenterPoint(itemNum), "warTale_itemNumBg.png", CCRect(20,7,1,1), CCSizeMake(50, 20), {anchorCcp=ccp(0.5, 0.5),childNum=-1})
                    end
                end
            end
        end
    end
    if rNum > 5 then
        local function eventHandler(handler, fn, index, cel)
            if fn == "numberOfCellsInTableView" then
                return 1
            elseif fn == "tableCellSizeForIndex" then
                local tmpSize
                tmpSize = CCSizeMake(rNum*80+10, 95)
                return tmpSize
            elseif fn == "tableCellAtIndex" then
                local cell = CCTableViewCell:new()
                cell:autorelease()
                initRewards(cell, 0)
                return cell
            elseif fn == "ccTouchBegan" then
                return true
            elseif fn == "ccTouchMoved" then
            elseif fn == "ccTouchEnded" then
            end
        end
        local function callback(...)
            return eventHandler(...)
        end
        local hd = LuaEventHandler:createHandler(callback)
        rewardTv = LuaCCTableView:createHorizontalWithEventHandler(hd, CCSizeMake(G_getW(cellBg)-startX-7, 95), nil)
        rewardTv:setPosition(ccp(startX, 0))
        rewardTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
        cellBg:addChild(rewardTv, 2)
        rewardTv:setMaxDisToBottomOrTop(20)
    else
        initRewards(cellBg, startX)
    end
end