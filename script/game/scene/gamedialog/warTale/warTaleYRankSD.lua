-- 昨日排行
warTaleYRankSD=newSmallDialog:new()

function warTaleYRankSD:new()
    local nc={

    }

    setmetatable(nc,self)
    self.__index=self
    return nc
end

function warTaleYRankSD:initContent()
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
    G_addBtn(bgSp, self.layerNum, ccp(516, bgH), "", "warTale_btnClose.png", "warTale_btnClose.png", closeFunc, {anchorCcp=ccp(0.5,0),childNum=1,touchNum=8})
    -- 标题
    self.titleLb:setVisible(false)
    local titleBg = G_addSp(bgSp, ccp(self.bgW/2, bgH-40), "warTale_sdTitleBg.png", {childNum=2,anchorCcp=ccp(0.5, 1)})
    G_addLb(titleBg, getCenterPoint(titleBg), self.titleStr, G_getLS(20,18), {anchorCcp = ccp(0.5, 0.5)})

    local vo = warTaleVoApi:getVo()

    self.cellBgW = 460
	self.rankTextPosXTb = {68, self.cellBgW/2, self.cellBgW-90}

	-- 排行榜标题
    local rankTitleBg = G_addScale9Sp(self.bgSprite, ccp(self.bgW/2, self.bgH-90), "warTale_itemBg.png", CCRect(10,15,1,1), CCSizeMake(self.cellBgW, 35), {anchorCcp=ccp(0.5,1),childNum=1})
	local titleLbY = G_getH(rankTitleBg)/2
	G_addLb(rankTitleBg, ccp(self.rankTextPosXTb[1],titleLbY), getlocal("rank"), G_getLS(20, 18), {childNum=4,anchorCcp = ccp(0.5, 0.5)})
    G_addLb(rankTitleBg, ccp(self.rankTextPosXTb[2],titleLbY), getlocal("playerRole"), G_getLS(20, 18), {childNum=4,anchorCcp = ccp(0.5, 0.5)})
    G_addLb(rankTitleBg, ccp(self.rankTextPosXTb[3],titleLbY), getlocal("warTale_lb27"), G_getLS(20, 18), {childNum=4,anchorCcp = ccp(0.5, 0.5)})

	-- tv
	local vo = warTaleVoApi:getVo()
    local tvY = 40
    local tvH = self.bgH - 130 - tvY
    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(tvCallBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW, tvH),nil)
    self.tv:setPosition(ccp(0,tvY))
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-9)
    self.tv:setMaxDisToBottomOrTop(100)
    self.bgSprite:addChild(self.tv, 3)

    if #vo.yRankList == 0 then
        G_addWrapLb(self.bgSprite,ccp(self.bgW/2, tvY+tvH/2),getlocal("serverWarLocal_noData"),G_getLS(20,16),self.bgW-20,{anchorCcp=ccp(0.5,0.5),lbType="center",fColor=G_ColorBlack})
    end
end

function warTaleYRankSD:eventHandler(handler,fn,idx,cel)
    local vo = warTaleVoApi:getVo()
    local cellH = 85
    if fn=="numberOfCellsInTableView" then
        return #vo.yRankList
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.bgW, cellH)
    elseif fn=="tableCellAtIndex" then

        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellBg = G_addScale9Sp(cell, ccp(self.bgW/2, cellH), "warTale_itemBg.png", CCRect(10,15,1,1), CCSizeMake(self.cellBgW, 80), {anchorCcp=ccp(0.5,1),childNum=1})
        if idx + 1 < 4 then
            G_addSp(cellBg, ccp(self.rankTextPosXTb[1],cellH/2), "common_rank"..(idx+1).."Icon.png", {anchorCcp=ccp(0.5,0.5),childNum=1})
        else
            G_addLb(cellBg, ccp(self.rankTextPosXTb[1],cellH/2), idx+1, 20, {anchorCcp = ccp(0.5, 0.5),childNum=2,fColor=G_ColorBlack})
        end
    
        G_addLb(cellBg, ccp(self.rankTextPosXTb[2],cellH/2), vo.yRankList[idx+1][4], G_getLS(20,18), {anchorCcp = ccp(0.5, 0.5),childNum=2,fColor=G_ColorBlack})
        G_addLb(cellBg, ccp(self.rankTextPosXTb[3],cellH/2), vo.yRankList[idx+1][2], G_getLS(20,18), {anchorCcp = ccp(0.5, 0.5),childNum=2,fColor=G_ColorBlack})
        
        return cell
    elseif fn=="ccTouchBegan" then
        isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end

function warTaleYRankSD:tvHandler(cell,idx,cellH)

end

function warTaleYRankSD:tick() 
    
end

function warTaleYRankSD:disposeOther() 
    
end