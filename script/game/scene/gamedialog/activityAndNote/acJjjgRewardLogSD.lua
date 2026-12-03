-- 集结进攻 奖励获取记录弹板
acJjjgRewardLogSD=newSmallDialog:new()

function acJjjgRewardLogSD:new(report, costItem)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.report = report
    nc.eachLineNum = 5
    nc.costItem = costItem
    nc.tvW = 540

    G_ap("public/acJjjg/acJjjgImages")
	return nc
end

function acJjjgRewardLogSD:disposeOther()
    G_rp("public/acJjjg/acJjjgImages")
end

function acJjjgRewardLogSD:initOtherParams(params)
    if params.bkg then
        self.bkg = params.bkg
    end
    
    if params.bkgRect then
        self.bkgRect = params.bkgRect
    end

    if params.bottomDeco then
        self.bottomDeco = params.bottomDeco
    end

    if params.closeBtnPic then
        self.closeBtnPic = params.closeBtnPic
    end

    if params.tvW then
        self.tvW = params.tvW
    end
end

function acJjjgRewardLogSD:getCellH()
    local cellH = 0
    local bkgHTb = {}
    local eachLineH = 95
    local otherH = 60
    for i = 1, SizeOfTable(self.report), 1 do

        if self.report[i] then
            local rData = self.report[i][3] or {}
            local rFormat = {}
            for k, v in pairs(rData) do
                table.insert(rFormat, FormatItem(v)[1])
            end

            if SizeOfTable(rFormat) > 0 then
                local lineNum = math.ceil(SizeOfTable(rFormat)/self.eachLineNum)
                local eachH = lineNum*eachLineH + otherH
                table.insert(bkgHTb, eachH-5)
    
                cellH = cellH + eachH
            end 
        end
   
    end
    return cellH, bkgHTb
end

function acJjjgRewardLogSD:initContent()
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

    -- self.report = {
    --     {1994003290, 1, {{u={{r1=100,index=1,isF=0.1},{r2=100,index=2,isF=0.1},{r3=100,index=3,isF=0.1},{r4=100,index=4,isF=0.1},{gold=100,index=5,isF=0.1}}}}},
    --     {1994003290, 2, {{u={{r1=100,index=1,isF=0.1},{r2=100,index=2,isF=0.1},{r3=100,index=3,isF=0.1},{r4=100,index=4,isF=0.1},{gold=100,index=5,isF=0.1}}}}},
    --     {1994003290, 3, {{u={{r1=100,index=1,isF=0.1},{r2=100,index=2,isF=0.1},{r3=100,index=3,isF=0.1},{r4=100,index=4,isF=0.1},{gold=100,index=5,isF=0.1}}}}}
    -- }


    -- tv
    self.eachLineNum = 5
    local cellHeight, bkgHTb = self:getCellH()
    self.cellHeight = cellHeight
    self.bkgHTb = bkgHTb
    if self.costItem == -1 then
        self.costProp = nil
    elseif self.costItem ~= nil then
        self.costProp = self.costItem
    else
        self.costProp = acJjjgVoApi:getAttackCostPropInfo()
    end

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

function acJjjgRewardLogSD:eventHandler(handler,fn,idx,cel)
    local iconH = 95

    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
		tmpSize = CCSizeMake(self.tvW, self.cellHeight)
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local bgY = self.cellHeight
        for i = 1, #self.report, 1 do
            local rInfo = self.report[i]

            local bkgH = self.bkgHTb[i]
            -- 背景
            local rBg = G_addScale9Sp(cell, ccp(self.tvW/2, bgY), "newUI_bkg6.png", CCRect(15, 15, 1, 1), CCSizeMake(self.tvW-10, bkgH), {anchorCcp=ccp(0.5, 1), childNum=1})
            -- 标题条
            local titleBg = G_addScale9Sp(rBg, ccp(0, bkgH), "ac_jjjg_titleBg.png", CCRect(240, 18, 1, 1), CCSizeMake(G_getW(rBg), 36), {anchorCcp=ccp(0, 1), childNum=1})
            -- 获奖时间
            if rInfo[1] then
                local timeStr = G_getDataTimeStr(rInfo[1])
                G_addLb(titleBg, ccp(30, G_getH(titleBg)/2), timeStr, G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})
            end
            -- 进攻次数展示
            if self.costProp then
                local costSp = G_getItemIcon(self.costProp, 35, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
                costSp:setAnchorPoint(ccp(0, 0.5))
                costSp:setPosition(ccp(425, G_getH(titleBg)/2))
                costSp:setTouchPriority(-(self.layerNum-1)*20-6)
                titleBg:addChild(costSp, 1)
                local costNumLb = G_addLb(titleBg, ccp(costSp:getPositionX()+35+5, G_getH(titleBg)/2), "x"..(rInfo[2] or 0), G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})    
            end

            -- 奖励展示
            local rData  = rInfo[3] or {}
            local showTb = {}
            for k, v in pairs(rData) do
                table.insert(showTb, FormatItem(v)[1])
            end
            
            local lineNum = math.ceil(SizeOfTable(showTb)/self.eachLineNum)
            local midW1=10
            local itemWidth = 80
            local sx = (self.dialogWidth - (itemWidth*self.eachLineNum) - midW1 * (self.eachLineNum - 1))/2
            local posY = bkgH - 53 - itemWidth/2

            for j = 1, lineNum, 1 do
                for ii = 1, self.eachLineNum, 1 do
                    local rIndex = (j-1)*self.eachLineNum+ii
                    if showTb[rIndex] then
                        local rewardData = showTb[rIndex]
                        local posX = sx + (ii-1)*(itemWidth + midW1)
        
                        local icon,iconScale = G_getItemIcon(showTb[rIndex],itemWidth,true,self.layerNum)
                        icon:setTouchPriority(-(self.layerNum-1)*20-4)
                        icon:setAnchorPoint(ccp(0.5, 0.5))
                        icon:setPosition(posX+itemWidth/2, posY)
                        rBg:addChild(icon, 1)
        
                        if rewardData.type=="p" then
                            G_showPropDetail2(rewardData.key,icon,nil,nil,self.layerNum,nil,-326,nil,-(self.layerNum-1)*20-5)
                        end
        
                        local numLabel = GetTTFLabel("x"..FormatNumber(rewardData.num), 20)
                        numLabel:setAnchorPoint(ccp(1, 0))
                        numLabel:setPosition(ccp(icon:getPositionX()+itemWidth/2-5, icon:getPositionY()-itemWidth/2+5))
                        rBg:addChild(numLabel, 2)

                        -- 机甲芯片的特殊处理
                        if rewardData.type=="mecha" and rewardData.eType == "c" and rInfo[4] and rInfo[4][rIndex] then

                            local function showChipsDetail()
                                if G_checkClickEnable()==false then
                                    do
                                        return
                                    end
                                else
                                    base.setWaitTime=G_getCurDeviceMillTime()
                                end
                                PlayEffect(audioCfg.mouseClick)
                
                                mechaVoApi:showCpuCardSD(self.layerNum+1, self, rInfo[4][rIndex])
                            end
                            G_addScale9Sp(rBg, ccp(icon:getPositionX(), posY), "BlackBg.png",CCRect(2,2,2,2), CCSizeMake(itemWidth, itemWidth), {anchorCcp=ccp(0.5, 0.5), childNum=2, opacity=0, touchNum=5, layerNum=self.layerNum, callFun=showChipsDetail})
                        end
                    end
                end

                posY = posY - iconH
            end
            bgY = bgY - bkgH - 5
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