-- 地心挖掘 抽奖记录弹板
acDxwjDrawLogSD=newSmallDialog:new()

function acDxwjDrawLogSD:new(report)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.report = report
    nc.tvW = 540

    G_ap("public/acYlbd/acYlbdImages")
	return nc
end

function acDxwjDrawLogSD:disposeOther()
    G_rp("public/acYlbd/acYlbdImages")
end

function acDxwjDrawLogSD:initOtherParams(params)
    if params.bkg then
        self.bkg = params.bkg
    end
end


function acDxwjDrawLogSD:initContent()
    -- 一行描述
    local botDescLb = G_addWrapLb(self.bgLayer, ccp(self.dialogWidth/2, 20), getlocal("allianceWar2_limitNumLog",{20}), G_getLS(20,18), self.dialogWidth-20, {anchorCcp=ccp(0.5, 0),lbType="center", childNum=1, fColor=ccc3(227, 139, 105)})

    -- self.report = { -- todo 测试数据
    --     -- {id, 伤害值, 奖励, 时间}
    --     {1, 100, {u={{r1=100,index=1,isF=0.1},{r2=100,index=2,isF=0.1},{r3=100,index=3,isF=0.1},{r4=100,index=4,isF=0.1},{gold=100,index=5,isF=0.1}}}, 1994003290},
    --     {1, 200, {u={{r1=100,index=1,isF=0.1},{r2=100,index=2,isF=0.1},{r3=100,index=3,isF=0.1},{r4=100,index=4,isF=0.1},{gold=100,index=5,isF=0.1}}}, 1994003290},
    --     {1, 300, {u={{r1=100,index=1,isF=0.1},{r2=100,index=2,isF=0.1},{r3=100,index=3,isF=0.1},{r4=100,index=4,isF=0.1},{gold=100,index=5,isF=0.1}}}, 1994003290},
    -- }

    -- tv
    self.cellHeight = 140

    local tvY = botDescLb:getPositionY()+G_getH(botDescLb)+15
    local tvX = self.dialogWidth/2-self.tvW/2
    
    local tvH = self.dialogHeight - 50 - tvY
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

function acDxwjDrawLogSD:eventHandler(handler,fn,idx,cel)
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
        local bgPic = tonumber(rInfo[1]) > 1 and "ac_ylbd_cellBg2.png" or "ac_ylbd_cellBg.png"
        local rBg = G_addScale9Sp(cell, ccp(self.dialogWidth/2, self.cellHeight), bgPic, CCRect(200,40,1,50), CCSizeMake(self.tvW-15, self.cellHeight-5), {anchorCcp=ccp(0.5,1),childNum=1})
        -- 标题条
        local titleLbY = G_getH(rBg) - 17
        -- 抽奖次数
        G_addLb(rBg, ccp(20, titleLbY), getlocal("ac_dxwj_lb_draw", {rInfo[1]}), G_getLS(20, 16), {anchorCcp=ccp(0, 0.5), childNum=2, fColor=ccc3(255, 255, 255)})
        -- 获奖时间
        if rInfo[3] then
            local timeStr = G_getDataTimeStr(rInfo[3])
            G_addLb(rBg, ccp(G_getW(rBg)-5, titleLbY), timeStr, G_getLS(20, 16), {anchorCcp=ccp(1, 0.5), childNum=2, fColor=ccc3(255, 255, 255)})
        end

        -- 奖励
        local rewards = {}
        for k, v in pairs(rInfo[2]) do
            if v[1] and next(v[1]) then
                table.insert(rewards, FormatItem(v[1])[1])
            end
            if v[2] and v[2][1] then
                local r = {dxwj={}}
                r.dxwj[v[2][1].b] = 1
                table.insert(rewards, FormatItem(r)[1])
            end
        end

        local rewardCount = #rewards
        local rewardTv
        local function initRewards(parent)
            if rewards then
                local iconSize = 80
                local spaceW = 12
                for k, item in pairs(rewards) do
                    local px, py = 20 + iconSize/2 + (k - 1) * (iconSize + spaceW), 10+iconSize/2
                    local isHideHasNum = false
                    if item.key == "b1" or item.key == "b2" then
                        isHideHasNum = true
                    end
                    local icon = G_addItem(parent,self.layerNum,ccp(px, py),iconSize,item,{isShowNum=true,anchorCcp=ccp(0.5,0.5),childNum=3,touchNum=3,isHideHasNum=isHideHasNum})
                end
            end
        end
        if rewardCount > 5 then
            local function eventHandler(handler, fn, index, cel)
                if fn == "numberOfCellsInTableView" then
                    return 1
                elseif fn == "tableCellSizeForIndex" then
                    local tmpSize
                    tmpSize = CCSizeMake(rewardCount * 92 + 40, self.cellHeight - 35)
                    return tmpSize
                elseif fn == "tableCellAtIndex" then
                    local cell = CCTableViewCell:new()
                    cell:autorelease()
                    initRewards(cell)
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
            rewardTv = LuaCCTableView:createHorizontalWithEventHandler(hd, CCSizeMake(G_getW(rBg), self.cellHeight-35), nil)
            rewardTv:setPosition(ccp(0, 0))
            rewardTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
            rBg:addChild(rewardTv, 2)
            rewardTv:setMaxDisToBottomOrTop(50)
        else
            initRewards(rBg)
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