
-- 战地孤岛 所有加成属性
warLandTotalAttSD=newSmallDialog:new()

function warLandTotalAttSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function warLandTotalAttSD:initOtherParams(params)
    
end

function warLandTotalAttSD:disposeOther()
    
end

function warLandTotalAttSD:initContent()

    self.contentBg:removeFromParentAndCleanup(true)
    self.contentBg = nil

    local attBgSp = G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, self.dialogHeight-55), "warLand_attBg1.png",CCRect(13, 13, 2, 2), CCSizeMake(self.dialogWidth-20, self.dialogHeight-80), {anchorCcp=ccp(0.5,1), childNum=1})

    -- local attTitleBgSp = G_addSp(attBgSp, ccp(G_getW(attBgSp)/2, G_getH(attBgSp)), "newUI_titleBkg3.png", {noTouch=true, anchorCcp=ccp(0.5, 1), childNum=1})

    -- G_addWrapLb(attTitleBgSp, ccp(G_getW(attTitleBgSp)/2,G_getH(attTitleBgSp)/2), getlocal("allianceDomain_main_add"), G_getLS(20,16), G_getW(attTitleBgSp), {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
    
    local attTb = warLandVoApi:getTotalAtt()
    local cellWidth, cellHeight = G_getW(attBgSp), 46
    local tvNum = #attTb


    local function showTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return tvNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(cellWidth, cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()
            
            local cellIdx = idx + 1
            local cellData = attTb[cellIdx]
            if cellData then

                if cellIdx % 2 == 0 then
                    G_addScale9Sp(cell, ccp(cellWidth/2,cellHeight/2), "warLand_attBg2.png", CCRect(23, 23, 2, 2), CCSizeMake(cellWidth, cellHeight), {anchorCcp=ccp(0.5,0.5), childNum=1})
                end

                G_addWrapLb(cell, ccp(40, cellHeight/2), cellData[1], G_getLS(20,16), 300, {anchorCcp=ccp(0,0.5), childNum=2, lbType="left", lbTypeV="center"})

                G_addLb(cell, ccp(415,cellHeight/2), redEquipVoApi:getEffectValueStr(cellData[3], cellData[2], true, nil, 4), G_getLS(20,16), {anchorCcp=ccp(0,0.5), childNum=2})
            end

            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end

    local hd=LuaEventHandler:createHandler(showTvCallBack)
    local listTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(cellWidth,G_getH(attBgSp)-10),nil)
    listTv:setPosition(0,5)
    listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    listTv:setMaxDisToBottomOrTop(50)
    attBgSp:addChild(listTv)
end



