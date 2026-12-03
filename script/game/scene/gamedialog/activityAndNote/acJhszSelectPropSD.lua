
-- 活动进化骰子 选择道具小界面
acJhszSelectPropSD=newSmallDialog:new()

function acJhszSelectPropSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acJhszSelectPropSD:dispose()

end

function acJhszSelectPropSD:initOtherParams(params)
    if params and params.selectCallBack then
        self.selectCallBack = params.selectCallBack
    end
    if params and params.canSelectTb then
        self.canSelectTb = params.canSelectTb
    end
    if params and params.defaulIdx then
        self.defaulIdx = params.defaulIdx
    end
end

function acJhszSelectPropSD:initContent()
    self:initLayer(self.contentBg)
    G_addScale9Sp(self.contentBg, ccp(self.conW/2,self.conH-5), "newUI_bkg6.png", CCRect(14, 14, 2, 2), CCSizeMake(self.conW-12, self.conH-115), {anchorCcp=ccp(0.5,1), childNum=0})  

    self.addTableViewForbidSp = true -- 增加屏蔽层
    self.tvForbidCfg = { {G_getPy(self.contentBg), G_getPy(self.contentBg)-G_getH(self.contentBg)}, 5}
end

function acJhszSelectPropSD:initLayer(layer)
    local cellHeight = 165
    local dataList = self.canSelectTb
    local rowNum = 4
    local cellNum = math.ceil((#dataList) / rowNum)
    local iconWidth = 130
    local posXTb = G_getIconSequencePosx(2,iconWidth,self.conW/2,rowNum)
    local listTv = nil
    local checkSpTb = {}
    local selectIdx = self.defaulIdx or 1

    local function clickCheck(p1,p2,tag)
        local i = tag - 10
        if selectIdx ~= i then
            if G_isNull(checkSpTb[selectIdx]) == false then
                G_changeSprite(checkSpTb[selectIdx], "newUI_check_1.png")
            end
            selectIdx = i
            if G_isNull(checkSpTb[selectIdx]) == false then
                G_changeSprite(checkSpTb[selectIdx], "newUI_check_2.png")
            end
        end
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

            local function checkTvScroll()
                if listTv and listTv:getScrollEnable()==true and listTv:getIsScrolled()==false then
                    return true
                else
                    return false
                end
            end

            for i = 1, rowNum, 1 do
                local cellIdx = idx * rowNum + i
                local cellData = dataList[cellIdx]
                if cellData then
                    
                    local itemSp = G_addItem(cell, self.layerNum, ccp(posXTb[i], cellHeight-10), 100, cellData, {showFdj=true, touchNum=3, callFun=checkTvScroll, anchorCcp=ccp(0.5,1), isShowNum=true})
                    
                    local checkSp = G_addSp(cell, ccp(G_getPx(itemSp),G_getPy(itemSp)-G_getH(itemSp)-5), "newUI_check_"..(selectIdx==cellIdx and 2 or 1)..".png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=1})
                    checkSpTb[cellIdx] = checkSp

                    local touchSp = G_addSp(checkSp, getCenterPoint(checkSp), "newUI_check_1.png", {touchNum=3, layerNum=self.layerNum, callFun=clickCheck, anchorCcp=ccp(0.5,0.5), childNum=1, tag=10+cellIdx})
                    touchSp:setVisible(false)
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
    listTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.conW,self.conH-115),nil)
    listTv:setPosition(0,110)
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
    G_addBtn(layer, self.layerNum, ccp(self.conW/2, 30), getlocal("ac_zzft_lb_btnSelect"), "newUI_btn5.png","newUI_btn5.png", confirm, {useBtn6=true, anchorCcp=ccp(0.5,0.5), childNum=1, touchNum=6})
    G_addWrapLb(layer, ccp(self.conW/2,80), getlocal("acJhsz_selectDesc"), G_getLS(20,16), self.conW-40, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center", fColor=G_weakWarningColor})
end


