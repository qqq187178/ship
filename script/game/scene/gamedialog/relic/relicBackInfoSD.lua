
-- 秘宝 背景文字介绍小界面
relicBackInfoSD=newSmallDialog:new()

function relicBackInfoSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function relicBackInfoSD:initOtherParams(params)
    if params and params.wordList then
        self.wordList = params.wordList
    end
end

function relicBackInfoSD:disposeOther()
    
end

function relicBackInfoSD:getWordHeight(cellIdx)
    local str = self.wordList[cellIdx]
    local lb = GetTTFLabelWrap(str,G_getLS(22,18),CCSizeMake(500,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    return G_getH(lb)
end

function relicBackInfoSD:initContent()

    self.contentBg:removeFromParentAndCleanup(true)
    self.contentBg = nil

    local tvBgSp = G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2,self.dialogHeight-55), "newUI_bkg6.png", CCRect(13, 13, 2, 2), CCSizeMake(self.dialogWidth-10, self.dialogHeight-80), {anchorCcp=ccp(0.5,1), childNum=1})
    
    local cellWidth = self.dialogWidth
    local tvNum = #self.wordList
    local function showTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return tvNum
        elseif fn=="tableCellSizeForIndex" then
            local cellHeight = self:getWordHeight(idx+1) + 25
            return CCSizeMake(cellWidth, cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()
            
            local cellIdx = idx + 1
            local wordStr = self.wordList[cellIdx]
            if wordStr then
                local cellHeight = self:getWordHeight(cellIdx) + 25
    
                local pointSp = G_addSp(cell, ccp(20,cellHeight-15), "relic_point.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})

                G_addWrapLb(cell, ccp(G_getPx(pointSp)+G_getW(pointSp)/2+5, G_getPy(pointSp)+G_getH(pointSp)/2+5), wordStr, G_getLS(22,18), 500, {anchorCcp=ccp(0, 1), childNum=1, lbType="left", lbTypeV="top"})

            end

            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end

    local hd=LuaEventHandler:createHandler(showTvCallBack)
    local listTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_getW(tvBgSp),G_getH(tvBgSp)-35),nil)
    listTv:setPosition(0,15)
    listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    listTv:setMaxDisToBottomOrTop(50)
    tvBgSp:addChild(listTv)
end



