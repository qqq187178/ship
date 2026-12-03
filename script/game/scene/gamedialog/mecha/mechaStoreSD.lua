
-- 灭世机甲 材料仓库
mechaStoreSD=newSmallDialog:new()

function mechaStoreSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function mechaStoreSD:dispose()

end

function mechaStoreSD:initOtherParams(params)
    
end

function mechaStoreSD:initContent()
    self:initLayer(self.contentBg)

    self.addTableViewForbidSp = true -- 增加屏蔽层
    self.tvForbidCfg = { {G_getPy(self.contentBg), G_getPy(self.contentBg)-G_getH(self.contentBg)}, 5}
end

function mechaStoreSD:initLayer(layer)
    local cellHeight = 100
    local oneRowNum = 5
    local dataList = mechaVoApi:getStorePropList(nil,true)
    local cellNum = math.ceil(SizeOfTable(dataList)/oneRowNum)
    local listTv = nil
    local posXTb = G_getIconSequencePosx(2,cellHeight,self.conW/2,oneRowNum)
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

            for k = 1, oneRowNum, 1 do
                local index = idx*oneRowNum + k
                local cellData = dataList[index]
                if cellData then
                    local itemIconSp,itemIconScale = G_addItem(cell, self.layerNum, ccp(posXTb[k],cellHeight/2), 80, cellData, {callFun=checkTvScroll,anchorCcp=ccp(0.5,0.5),touchNum=3,isShowNum=true})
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

    if cellNum < 1 then
        G_addWrapLb(layer, ccp(self.conW/2,self.conH/2), getlocal("bestMixer_item_no"), G_t4, 400, {anchorCcp=ccp(0.5,0.5), childNum=3, lbType="center", lbTypeV="center"})
    end
end


