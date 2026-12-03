-- 银龙部队 当前bosss伤害排行榜
acYlbdBossHurtRankSD=newSmallDialog:new()

function acYlbdBossHurtRankSD:new(rankList)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.tvW = 540
    self.rankList = rankList -- {uid, 伤害, 时间, 昵称}

    G_ap("public/acLzjs/acLzjsImages")

	return nc
end

function acYlbdBossHurtRankSD:disposeOther()
    G_rp("public/acLzjs/acLzjsImages")

end

function acYlbdBossHurtRankSD:initOtherParams(params)
    if params.bkg then
        self.bkg = params.bkg
    end
end


function acYlbdBossHurtRankSD:initContent()
    self.lbXTb = {70, self.dialogWidth/2, self.dialogWidth-70}

    -- 标题
    local titleBg = G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, self.dialogHeight-74), "newUI_bkg6.png", CCRect(10,10,1,1), CCSizeMake(self.dialogWidth-15, 35), {anchorCcp=ccp(0.5,0.5),childNum=1})
    local titleY = titleBg:getPositionY()
    local titleFontSize = G_getLS(20, 18)
    G_addWrapLb(self.bgLayer, ccp(self.lbXTb[1], titleY), getlocal("alliance_scene_rank"), titleFontSize, 100 , {anchorCcp=ccp(0.5, 0.5), lbType="center", childNum=4})
    G_addWrapLb(self.bgLayer, ccp(self.lbXTb[2], titleY), getlocal("heroTrial_help_title1"), titleFontSize, 200 , {anchorCcp=ccp(0.5, 0.5), lbType="center", childNum=4})
    G_addWrapLb(self.bgLayer, ccp(self.lbXTb[3], titleY), getlocal("ac_ylbd_lb_hurtRankTitle"), titleFontSize, 100, {anchorCcp=ccp(0.5, 0.5), lbType="center", childNum=4})

    -- tv
    self.cellHeight = 95
    self.bkgHTb = bkgHTb

    local tvY = 20
    local tvX = self.dialogWidth/2-self.tvW/2
    
    local tvH = self.dialogHeight - 90 - tvY
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(self.tvW, tvH),nil)
    self.tv:setPosition(ccp(tvX, tvY))
    self.tv:setMaxDisToBottomOrTop(80)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-7)
    self.bgLayer:addChild(self.tv,2)

    -- 没数据的提示
    local noDataLb = G_addLb(self.bgLayer, ccp(self.dialogWidth/2, tvY+tvH/2), getlocal("platWar_noRecord"), G_getLS(20,18), {anchorCcp=ccp(0.5, 0.5), childNum=3})
    noDataLb:setVisible(SizeOfTable(self.rankList) <= 0)

    local touchBlockTop=G_addScale9Sp(self.bgLayer, ccp(0, self.dialogHeight - 50), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0,0), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=6})
    local touchBlockBottom=G_addScale9Sp(self.bgLayer, ccp(0, tvY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0,1), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=6})
end

function acYlbdBossHurtRankSD:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return #self.rankList
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
		tmpSize = CCSizeMake(self.tvW, self.cellHeight)
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local rIndex = idx+1
        local rankData = self.rankList[rIndex]
        local bgStr = "ac_lzjs_rank_"..rIndex..".png"
        if idx >= 3 then
            bgStr = "newUI_bkg9.png"
        end

        local cellBg
        local bgW = 525
        if idx < 3 then 
            cellBg = G_addSp(cell, ccp(self.dialogWidth/2, self.cellHeight/2), bgStr, {anchorCcp=ccp(0.5, 0.5)})
            cellBg:setScaleX(bgW/G_getW(cellBg))
        else 
            cellBg = G_addScale9Sp(cell, ccp(self.dialogWidth/2, self.cellHeight/2), bgStr, CCRect(14,14,1,1), CCSizeMake(bgW, self.cellHeight-5), {anchorCcp=ccp(0.5, 0.5), childNum=1})
        end
        if idx < 3 then
            G_addSp(cell, ccp(self.lbXTb[1],self.cellHeight/2), "common_rank"..(rIndex).."Icon.png", {anchorCcp=ccp(0.5,0.5),childNum=2})
        else
            local numBg = G_addSp(cell, ccp(self.lbXTb[1],self.cellHeight/2), "common_rank4Icon.png", {anchorCcp=ccp(0.5, 0.5), childNum=3})
            G_addLb(numBg, ccp(G_getW(numBg)/2, G_getH(numBg)/2), rIndex, 20, {anchorCcp = ccp(0.5, 0.5),childNum=2})
        end
    
        -- 头像
        local params = {}
        params.posX = 155
        params.posY = self.cellHeight/2
        params.headWidth = 80
        params.parent = cell

        local picData = Split(tostring(rankData[5]), "-")
        params.pic = picData[1] or 1
        params.border = picData[2] or ""
        params.add = picData[3] or ""

        G_addPhotoCommon(params, true, 2)

        -- 玩家名字
        local nameLb = G_addWrapLb(cell, ccp(self.lbXTb[2], self.cellHeight/2), rankData[4], G_getLS(20, 18), 200, {anchorCcp=ccp(0.5, 0.5), lbType="center", childNum=2})
    
        -- 伤害
        local valueLb = G_addLb(cell, ccp(self.lbXTb[3], self.cellHeight/2), FormatNumber(rankData[2]), G_getLS(20,18), {anchorCcp=ccp(0.5, 0.5), childNum=2})
        
        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end