
-- 秘宝 所有加成属性小界面
relicTotalAttSD=newSmallDialog:new()

function relicTotalAttSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function relicTotalAttSD:initOtherParams(params)
    
end

function relicTotalAttSD:disposeOther()
    
end

function relicTotalAttSD:getCellHeight(cellIdx)
    local attTb = self:getCellData(cellIdx)
    return 30 + 5 + (#attTb * 46) + 10
end

function relicTotalAttSD:getCellData(cellIdx)
    if cellIdx == 1 then
        return relicVoApi:getTotalOwnAtt()
    else
        return relicVoApi:getTotalShowAtt()
    end
end

function relicTotalAttSD:initContent()

    self.contentBg:removeFromParentAndCleanup(true)
    self.contentBg = nil
    
    local cellWidth = self.dialogWidth
    local function showTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return 2
        elseif fn=="tableCellSizeForIndex" then
            local cellHeight = self:getCellHeight(idx+1) + 6
            return CCSizeMake(cellWidth, cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()
            
            local cellIdx = idx + 1
            local cellData = self:getCellData(cellIdx)
            if cellData then
                local cellHeight = self:getCellHeight(cellIdx) + 6

                local attBgSp = G_addScale9Sp(cell, ccp(cellWidth/2,cellHeight/2), "relic_attBg1.png", CCRect(39, 39, 2, 2), CCSizeMake(cellWidth-16, cellHeight-6), {anchorCcp=ccp(0.5,0.5), childNum=1})
    
                local titleBgSp = G_addSp(attBgSp, ccp(G_getW(attBgSp)/2,G_getH(attBgSp)), "relic_titleBg1.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=1})
                G_addWrapLb(titleBgSp, ccp(G_getW(titleBgSp)/2, G_getH(titleBgSp)/2), getlocal("relic_totalAttTitle"..cellIdx), G_getLS(20,16), 200, {anchorCcp=ccp(0.5, 0.5),childNum=1, lbType="center", lbTypeV="center"})
                
                local rowHeight = 46
                local posY = G_getH(attBgSp) - 35 - rowHeight/2
                for k, v in pairs(cellData) do
                    
                    if k % 2 == 1 then
                        G_addScale9Sp(attBgSp, ccp(G_getW(attBgSp)/2,posY), "relic_attBg2.png", CCRect(23, 23, 2, 2), CCSizeMake(G_getW(attBgSp)-20, rowHeight), {anchorCcp=ccp(0.5,0.5), childNum=1})
                    end

                    local attNameStr = cellIdx == 1 and getlocal("superEquip_attUp_"..v[1]) or v[1]
                    local attNameLb = G_addWrapLb(attBgSp, ccp(45, posY), attNameStr, G_getLS(20,16), 200, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})

                    local attKey = cellIdx == 1 and v[1] or v[3]
                    local attValueLb = G_addLb(attBgSp, ccp(380,G_getPy(attNameLb)), redEquipVoApi:getEffectValueStr(attKey, v[2], nil, nil, 4), G_getLS(20,16), {anchorCcp=ccp(0,0.5), childNum=1, fColor=G_ColorEquipGreen})

                    posY = posY - rowHeight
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
    local listTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.dialogWidth,self.dialogHeight-65),nil)
    listTv:setPosition(0,15)
    listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    listTv:setMaxDisToBottomOrTop(50)
    self.bgLayer:addChild(listTv)
end



