-- 银龙部队 进攻记录弹板
acYlbdAttackLogSD=newSmallDialog:new()

function acYlbdAttackLogSD:new(report)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.report = report
    nc.tvW = 540

	return nc
end

function acYlbdAttackLogSD:disposeOther()
end

function acYlbdAttackLogSD:initOtherParams(params)
    if params.bkg then
        self.bkg = params.bkg
    end
end


function acYlbdAttackLogSD:initContent()
    -- 一行描述
    local botDescLb = G_addWrapLb(self.bgLayer, ccp(self.dialogWidth/2, 20), getlocal("allianceWar2_limitNumLog",{20}), G_getLS(20,18), self.dialogWidth-20, {anchorCcp=ccp(0.5, 0),lbType="center", childNum=1, fColor=G_ColorGreen})

    -- 关闭按钮
    local function closeFunc()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        self:close()
    end
    local btnC, btncMenu = G_addBtn(self.bgLayer, self.layerNum, ccp(botDescLb:getPositionX(), botDescLb:getPositionY()+G_getH(botDescLb)+5), getlocal("fight_close"), "newUI_btn5.png", "newUI_btn5.png", closeFunc, {anchorCcp=ccp(0.5, 0), childNum=1, touchNum=8})

    -- self.report = { -- todo 测试数据
    --     -- {id, 伤害值, 奖励, 时间}
    --     {1, 100, {u={{r1=100,index=1,isF=0.1},{r2=100,index=2,isF=0.1},{r3=100,index=3,isF=0.1},{r4=100,index=4,isF=0.1},{gold=100,index=5,isF=0.1}}}, 1994003290},
    --     {1, 200, {u={{r1=100,index=1,isF=0.1},{r2=100,index=2,isF=0.1},{r3=100,index=3,isF=0.1},{r4=100,index=4,isF=0.1},{gold=100,index=5,isF=0.1}}}, 1994003290},
    --     {1, 300, {u={{r1=100,index=1,isF=0.1},{r2=100,index=2,isF=0.1},{r3=100,index=3,isF=0.1},{r4=100,index=4,isF=0.1},{gold=100,index=5,isF=0.1}}}, 1994003290},
    -- }

    -- tv
    self.cellHeight = 160
    self.bkgHTb = bkgHTb

    local tvY = btncMenu:getPositionY()+G_getH(btnC)+5
    local tvX = self.dialogWidth/2-self.tvW/2
    
    local tvH = self.dialogHeight - 55 - tvY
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
    noDataLb:setVisible(SizeOfTable(self.report) <= 0)

    local touchBlockTop=G_addScale9Sp(self.bgLayer, ccp(0, self.dialogHeight - 50), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0,0), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=6})
    local touchBlockBottom=G_addScale9Sp(self.bgLayer, ccp(0, tvY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0,1), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=6})
end

function acYlbdAttackLogSD:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return #self.report
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
		tmpSize = CCSizeMake(self.tvW, self.cellHeight)
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local bgY = self.cellHeight
        local bkgH = self.cellHeight - 5
        local rInfo = self.report[idx+1]

        -- 背景
        local rBg = G_addScale9Sp(cell, ccp(self.dialogWidth/2, self.cellHeight), "ac_ylbd_cellBg.png", CCRect(200,40,1,50), CCSizeMake(self.tvW-15, self.cellHeight-5), {anchorCcp=ccp(0.5,1),childNum=1})
        -- 标题条
        local titleLbY = G_getH(rBg) - 21
        -- 获奖时间
        if rInfo[4] then
            local timeStr = G_getDataTimeStr(rInfo[4])
            G_addLb(rBg, ccp(G_getW(rBg)-5, titleLbY), timeStr, G_getLS(20, 16), {anchorCcp=ccp(1, 0.5), childNum=2, fColor=ccc3(168, 168, 168)})
        end

        -- 部队等级
        local lvStr = getlocal("ac_ylbd_lb_bossName1", {rInfo[1]})
        local lvLb = G_addWrapLb(rBg, ccp(20, titleLbY), lvStr, G_getLS(20,16), 205, {anchorCcp=ccp(0, 0.5), lbType="left", childNum=2, fColor=ccc3(101, 227, 254)})
        -- 伤害值
        local lbHurt = G_addWrapLb(rBg, ccp(235, titleLbY), getlocal("ac_ylbd_lb_hurtValue", {FormatNumber(rInfo[2])}), G_getLS(20,16), 175, {anchorCcp=ccp(0, 0.5), lbType="left", childNum=2, fColor=ccc3(168, 168, 168)})
        -- 奖励
        local showTb = FormatItem(rInfo[3])
        local midW1=10
        local itemWidth = 80
        local sx = 65
        local posY = bkgH - 55 - itemWidth/2
        for k, v in pairs(showTb) do
            local rewardData = showTb[k]
            local posX = sx + (k-1)*(itemWidth + midW1)

            local icon,iconScale = G_getItemIcon(rewardData,itemWidth,true,self.layerNum)
            icon:setTouchPriority(-(self.layerNum-1)*20-4)
            icon:setAnchorPoint(ccp(0.5, 0.5))
            icon:setPosition(posX, posY)
            rBg:addChild(icon, 1)

            if rewardData.type=="p" then
                G_showPropDetail2(rewardData.key,icon,nil,nil,self.layerNum,nil,-326,nil,-(self.layerNum-1)*20-5)
            end

            local numLabel = GetTTFLabel("x"..FormatNumber(rewardData.num), 20)
            numLabel:setAnchorPoint(ccp(1, 0))
            numLabel:setPosition(ccp(icon:getPositionX()+itemWidth/2-5, icon:getPositionY()-itemWidth/2+5))
            rBg:addChild(numLabel, 2)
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