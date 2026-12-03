
-- 仿生聚能炉 奖励预览
acFsjnlRwdDisplaySD=newSmallDialog:new()

function acFsjnlRwdDisplaySD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acFsjnlRwdDisplaySD:dispose()
end

function acFsjnlRwdDisplaySD:initOtherParams(params)
end

function acFsjnlRwdDisplaySD:initContent()
    self:initLayer(self.contentBg)

    self.addTableViewForbidSp = true -- 增加屏蔽层
    self.tvForbidCfg = { {G_getPy(self.contentBg), G_getPy(self.contentBg)-G_getH(self.contentBg)}, 6}
end

function acFsjnlRwdDisplaySD:initLayer(layer)
    local dataList = {{},{}}
    dataList[1] = FormatItem(acFsjnlVoApi:getCfg("p2"),nil,true)
    dataList[2] = FormatItem(acFsjnlVoApi:getCfg("p3"),nil,true)
    local cellNum = 2
    local listTv = nil
    -- 显示部队列表
    local function showTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            local cellIdx = idx + 1
            local cellData = dataList[cellIdx]
            local cellHeight = 180
            if cellData then
                if #cellData > 5 then
                    cellHeight = 280
                end
            end
            return CCSizeMake(self.conW, cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local function checkTvScroll()
                if listTv and listTv:getScrollEnable()==true and listTv:getIsScrolled()==false then
                    return true
                else
                    return false
                end
            end

            local cellIdx = idx + 1
            local cellData = dataList[cellIdx]
            local cellHeight = 180
            if cellData then
                if #cellData > 5 then
                    cellHeight = 280
                end
            end
            if cellData then
                local bgSp = G_addScale9Sp(cell, ccp(self.conW/2, cellHeight/2), "newUI_bkg9.png", CCRect(13, 13, 2, 2), CCSizeMake(self.conW-10,cellHeight-5), {anchorCcp=ccp(0.5,0.5), childNum=1})
                local titleBgSp = G_addSp(bgSp, ccp(G_getW(bgSp)/2,G_getH(bgSp)), "newUI_titleBkg3.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=1})
                G_addWrapLb(titleBgSp, ccp(G_getW(titleBgSp)/2,G_getH(titleBgSp)/2), getlocal("acFsjnl_showRwdTitle"..cellIdx), G_getLS(20,16), 200, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
                G_addWrapLb(bgSp, ccp(G_getW(bgSp)/2,G_getH(bgSp)-50), getlocal("ac_ddp_lp_title2"), G_getLS(20,16), 400, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center", fColor=G_weakWarningColor})

                local rwdNum = #cellData
                local posXTb = G_getIconSequencePosx(1, 100, 15, 5)
                for k, v in pairs(cellData) do
                    G_addItem(bgSp, self.layerNum, ccp(posXTb[(k-1)%5+1],G_getH(bgSp)-75-100*math.floor((k-1)/5)), 80, v, {callFun=checkTvScroll,anchorCcp=ccp(0,1),touchNum=3,isShowNum=true})
                end
            end

            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end

    local hd=LuaEventHandler:createHandler(showTvCallBack)
    listTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.conW,self.conH-10),nil)
    listTv:setPosition(0,5)
    listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    listTv:setMaxDisToBottomOrTop(50)
    layer:addChild(listTv)
end


