
-- 飞鹰计划 奖励预览
acFyjhRwdDisplaySD=newSmallDialog:new()

function acFyjhRwdDisplaySD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acFyjhRwdDisplaySD:dispose()
end

function acFyjhRwdDisplaySD:initOtherParams(params)
end

function acFyjhRwdDisplaySD:initContent()
    self:initLayer(self.contentBg)

    self.addTableViewForbidSp = true -- 增加屏蔽层
    self.tvForbidCfg = { {G_getPy(self.contentBg), G_getPy(self.contentBg)-G_getH(self.contentBg)}, 6}
end

function acFyjhRwdDisplaySD:initLayer(layer)

    local headerBg = G_addScale9Sp(layer, ccp(self.conW/2, self.conH-10), "newUI_bkg9.png", CCRect(13, 13, 2, 2), CCSizeMake(self.conW-16,30), {anchorCcp=ccp(0.5,1), childNum=1})

    G_addWrapLb(headerBg, ccp(50,G_getH(headerBg)/2), getlocal("ac_fyjh_map"), G_getLS(20,16), 100, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

    G_addWrapLb(headerBg, ccp(312,G_getH(headerBg)/2), getlocal("award"), G_getLS(20,16), 200, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

    local dataList = acFyjhVoApi:getCfg("levelList")
    local cellNum = #dataList - 1
    local cellHeight = 105
    local listTv = nil
    -- 显示部队列表
    local function showTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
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
            if cellData then
                local bgSp = G_addScale9Sp(cell, ccp(self.conW/2, cellHeight/2), "acFyjh_rwdBg.png", CCRect(29, 29, 2, 2), CCSizeMake(self.conW-16,cellHeight-5), {anchorCcp=ccp(0.5,0.5), childNum=1})
                G_addSp(bgSp, ccp(100,G_getH(bgSp)/2), "acFyjh_rwdLine.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=3})

                local mapStr = getlocal("ac_fyjh_mapName",{cellData.level})
                G_addWrapLb(bgSp, ccp(50,G_getH(bgSp)/2), mapStr, G_getLS(20,16), 95, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

                local isPass = acFyjhVoApi:checkIsPass(cellData.level)
                local rwdTb = FormatItem(cellData.r, nil, true)
                local rwdNum = #rwdTb
                local posXTb = G_getIconSequencePosx(1, 70, 105, 6)
                for k, v in pairs(rwdTb) do
                    local iconSp = G_addItem(bgSp, self.layerNum, ccp(posXTb[(k-1)%6+1],G_getH(bgSp)/2), 60, v, {callFun=checkTvScroll,anchorCcp=ccp(0,0.5),touchNum=3,isShowNum=true,showFdj=true})

                    if isPass == true then
                        local blackBgSp = G_addScale9Sp(iconSp, ccp(G_getW(iconSp)/2, G_getH(iconSp)/2), "BlackAlphaBg.png", CCRect(29, 29, 2, 2), CCSizeMake(100,100), {anchorCcp=ccp(0.5,0.5), childNum=20})

                        G_addSp(blackBgSp, ccp(G_getW(blackBgSp)/2, G_getH(blackBgSp)/2), "newUI_checkFlag_2.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1, scale=1/0.6})
                    end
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
    listTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.conW,G_getPy(headerBg)-G_getH(headerBg)-5-175),nil)
    listTv:setPosition(0,175)
    listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    listTv:setMaxDisToBottomOrTop(50)
    layer:addChild(listTv)

    local bottomBg = G_addSp(layer, ccp(self.conW/2,65), "acFyjh_rwdCellBg.png", {noTouch=true, anchorCcp=ccp(0.5,0), childNum=1})

    G_addWrapLb(bottomBg, ccp(50,50), getlocal("ac_fyjh_mapFor"), G_getLS(20,16), 95, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center", fColor=G_newColorBlue1})

    local rwdTb = FormatItem(dataList[#dataList].r, nil, true)
    local rwdNum = #rwdTb
    local posXTb = G_getIconSequencePosx(1, 70, 107, 6)
    for k, v in pairs(rwdTb) do
        G_addItem(bottomBg, self.layerNum, ccp(posXTb[(k-1)%6+1],50), 60, v, {anchorCcp=ccp(0,0.5),touchNum=6,isShowNum=true,showFdj=true})
    end

    G_addWrapLb(layer, ccp(self.conW/2,30), getlocal("ac_fyjh_mapForBottomDesc",{acFyjhVoApi:getCfg("loopLevel")-1}), G_getLS(20,16), 400, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center", fColor=G_weakWarningColor})
end


