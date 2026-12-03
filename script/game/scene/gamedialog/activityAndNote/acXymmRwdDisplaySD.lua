
-- 幸运密码 奖励预览
acXymmRwdDisplaySD=newSmallDialog:new()

function acXymmRwdDisplaySD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acXymmRwdDisplaySD:dispose()
end

function acXymmRwdDisplaySD:initOtherParams(params)
end

function acXymmRwdDisplaySD:initContent()
    self:initLayer(self.contentBg)

    self.addTableViewForbidSp = true -- 增加屏蔽层
    self.tvForbidCfg = { {G_getPy(self.contentBg), G_getPy(self.contentBg)-G_getH(self.contentBg)}, 6}
end

function acXymmRwdDisplaySD:initLayer(layer)
    local dataList = {{},{}}
    dataList[1] = FormatItem(acXymmVoApi:getCfg("pool2"),nil,true)
    dataList[2] = FormatItem(acXymmVoApi:getCfg("pool1"),nil,true)
    local cellNum = 2
    local listTv = nil
    -- 显示部队列表
    local function showTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            local cellIdx = idx + 1
            local cellHeight = 100 + 80
            if cellIdx > 1 then
                cellHeight = 1700 + 80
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
            local cellHeight = 100 + 80
            if cellIdx > 1 then
                cellHeight = 1700 + 80
            end
            if cellData then
                local bgSp = G_addScale9Sp(cell, ccp(self.conW/2, cellHeight/2), "newUI_bkg9.png", CCRect(13, 13, 2, 2), CCSizeMake(self.conW-10,cellHeight-5), {anchorCcp=ccp(0.5,0.5), childNum=1})
                local titleBgPic = cellIdx == 1 and "acXymm_titleBg.png" or "newUI_titleBkg3.png"
                local titleBgSp = G_addSp(bgSp, ccp(G_getW(bgSp)/2,G_getH(bgSp)), titleBgPic, {noTouch=true, anchorCcp=ccp(0.5,1), childNum=1})
                G_addWrapLb(titleBgSp, ccp(G_getW(titleBgSp)/2,G_getH(titleBgSp)/2), getlocal("acXymm_rwdTitle"..cellIdx), G_getLS(20,16), 200, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
                G_addWrapLb(bgSp, ccp(G_getW(bgSp)/2,G_getH(bgSp)-50), getlocal("ac_ddp_lp_title2"), G_getLS(20,16), 400, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center", fColor=G_weakWarningColor})

                local rwdNum = #cellData
                local posXTb = G_getIconSequencePosx(2, 100, G_getW(bgSp)/2, 5)
                local iconW = 80
                for k, v in pairs(cellData) do
                    local iconSp = G_addItem(bgSp, self.layerNum, ccp(posXTb[(k-1)%5+1],G_getH(bgSp)-75-45-100*math.floor((k-1)/5)), 80, v, {callFun=checkTvScroll,anchorCcp=ccp(0.5,0.5),touchNum=3,isShowNum=false})
                    G_addWrapLb(bgSp, ccp(G_getPx(iconSp)+iconW/2-3,G_getPy(iconSp)-iconW/2), "x"..v.num, 20, iconW, {anchorCcp=ccp(1,0), childNum=4, lbType="right", lbTypeV="bottom"})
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


