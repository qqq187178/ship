acHwlkSelectSD=newSmallDialog:new()

function acHwlkSelectSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acHwlkSelectSD:dispose()

end

function acHwlkSelectSD:initOtherParams(params)
    if params and params.selectCallBack then
        self.selectCallBack = params.selectCallBack
    end
    if params and params.canSelectTb then
        self.canSelectTb = params.canSelectTb
    end
end

function acHwlkSelectSD:initContent(layer)
	local layer = self.contentBg
    local cellHeight = 100
    local dataList = self.canSelectTb
    local rowNum=5
    local cellNum = math.ceil((#dataList) / rowNum)
    local iconWidth = 100
    local posXTb = G_getIconSequencePosx(2,iconWidth,self.conW/2,rowNum)
    local listTv = nil
    local selectSpTb = {}
    local selectIdx = 0

    local iconBkg = G_addSp(self.contentBg, ccp(self.conW*0.5, self.conH-80), "acHwlkRewardBkg.png", {anchorCcp=ccp(0.5,0.5), childNum=5})
    G_addSp(iconBkg, G_getC(iconBkg), "acHwlkPlus.png", {anchorCcp=ccp(0.5, 0.5)})
    G_addScale9Sp(self.contentBg, ccp(self.conW/2,self.conH-160), "newUI_bkg6.png", CCRect(14, 14, 2, 2), CCSizeMake(self.conW-12, 220), {anchorCcp=ccp(0.5,1), childNum=0})

    local function clickCheck(cidx, sx, sy)
        selectIdx = cidx
        for k,v in pairs(selectSpTb) do
        	v:setVisible(false)
        end
        selectSpTb[cidx]:setVisible(true)
        iconBkg:removeAllChildrenWithCleanup(true)
        G_addItem(iconBkg, self.layerNum, ccp(G_getW(iconBkg)*0.5, G_getH(iconBkg)*0.5+3), 80, dataList[cidx], {showFdj=true, touchNum=3, anchorCcp=ccp(0.5,0.5), isShowNum=true})
    end

    -- 显示部队列表
    local function showTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(self.conW, cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            for i = 1, rowNum, 1 do
                local cellIdx = idx * rowNum + i
                local cellData = dataList[cellIdx]
                local sx,sy=posXTb[i], cellHeight-10
                if cellData then
                    G_addItem(cell, self.layerNum, ccp(sx,sy), 80, cellData, {showFdj=true, touchNum=3, callFun=function()
                    	clickCheck(cellIdx, sx, sy)
                		return true
                    end, anchorCcp=ccp(0.5,1), isShowNum=true})
                    local selectSp = G_addSp(cell, ccp(sx,sy+3), "acHwlkSelect.png", {anchorCcp=ccp(0.5,1), childNum=5})
                    selectSp:setVisible(false)
                    table.insert(selectSpTb, selectSp)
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
    listTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.conW,190),nil)
    listTv:setPosition(0,120)
    listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    listTv:setMaxDisToBottomOrTop(50)
    layer:addChild(listTv,1)

    local function confirm()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local cb = self.selectCallBack
        self:close()
        if cb then
            cb(selectIdx)
        end
    end
    G_addBtn(layer, self.layerNum, ccp(self.conW/2, 68), getlocal("ac_zzft_lb_btnSelect"), "newUI_btn4.png","newUI_btn4.png", confirm, {anchorCcp=ccp(0.5,0.5), childNum=1, touchNum=6})
    -- G_addWrapLb(layer, ccp(self.conW/2,25), getlocal("acJhsz_selectDesc"), G_getLS(20,16), self.conW-20, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center", fColor=G_weakWarningColor})
end


