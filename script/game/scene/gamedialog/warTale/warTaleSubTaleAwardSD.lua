-- 传记解锁奖励
warTaleSubTaleAwardSD=newSmallDialog:new()

function warTaleSubTaleAwardSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    base:addNeedRefresh(self)

    return nc
end

function warTaleSubTaleAwardSD:disposeOther() 
    base:removeFromNeedRefresh(self)
    if otherGuideMgr and otherGuideMgr.isGuiding and otherGuideMgr.curStep == 168 then
		otherGuideMgr:toNextStep()
	end
end

function warTaleSubTaleAwardSD:initContent()
    self.bgLayer:setOpacity(0)
    self.closeBtnItem:setPosition(9999,9999)

    -- 背景图
    local bgSp = G_addSp_noPlist(self.bgLayer, "public/warTale/warTale_sdBg_M.png", ccp(self.dialogWidth/2,self.dialogHeight/2), {anchorCcp=ccp(0.5, 0.5), childNum=1})
    local bgH = G_getH(bgSp)
    self.bgSprite = bgSp
    self.bgH = bgH
    self.bgW = G_getW(bgSp)
    -- 关闭按钮
    local function closeFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:closeNew()
    end
    G_addBtn(bgSp, self.layerNum, ccp(516, bgH), "", "warTale_btnClose.png", "warTale_btnClose.png", closeFunc, {anchorCcp=ccp(0.5,0),childNum=1,touchNum=8})
    -- 标题
    self.titleLb:setVisible(false)
    local titleBg = G_addSp(bgSp, ccp(self.bgW/2, bgH-40), "warTale_sdTitleBg.png", {childNum=2,anchorCcp=ccp(0.5, 1)})
    G_addLb(titleBg, getCenterPoint(titleBg), getlocal("award"), G_getLS(20,18), {anchorCcp = ccp(0.5, 0.5)})

    local cfg = warTaleVoApi:getCfg()
    if otherGuideMgr and otherGuideMgr.isGuiding and (otherGuideMgr.curStep == 167) then
		otherGuideMgr:toNextStep()
	end

    local cellH = 145
    local tvY = 40
    local tvH = self.bgH-120
    self.tvCellH = cellH
    self.totalLen = #cfg.Det[self.dataTb.taleType]
    self.tvLen = 10
	local len = self.tvLen
	local isMoved
	local function callFun(cell,idx,cellH)
		self:tvHandler(cell,idx,cellH)
	end
	local function callFun2(isMoved)
		isMoved = isMoved
	end
	self.tv = self:selfAddTV(self.bgSprite, ccp(0, tvY), self.layerNum, CCSizeMake(self.bgW, tvH), callFun, callFun2, cellH, len, {childNum=3,touchNum=4})

    -- 防止点穿
    local touchBlockTop=G_addScale9Sp(self.bgSprite, ccp(G_getW(self.bgSprite)/2, tvY+tvH), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_getW(self.bgSprite), G_SH), {anchorCcp=ccp(0.5, 0), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=5})
    local touchBlockBot=G_addScale9Sp(self.bgSprite, ccp(G_getW(self.bgSprite)/2, tvY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_getW(self.bgSprite), G_SH), {anchorCcp=ccp(0.5, 1), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=5})
end

function warTaleSubTaleAwardSD:tvHandler(cell,idx,cellH)
    local vo = warTaleVoApi:getVo()
    local cfg = warTaleVoApi:getCfg().Det[self.dataTb.taleType][idx+1]
    local cellBg = G_addSp(cell, ccp((self.bgW)/2,cellH), "warTale_saBg.png", {anchorCcp=ccp(0.5,1), childNum=1})
    if vo.subRewardTb[self.dataTb.taleType] >= idx+1 then
        local maskBg = G_addScale9Sp(cellBg, getCenterPoint(cellBg), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_getW(cellBg), G_getH(cellBg)), {anchorCcp=ccp(0.5, 0.5), childNum=4, opacity=255})
        local getMark = G_addSp(maskBg, ccp(G_getW(maskBg)/2,G_getH(maskBg)/2), "warTale_getMark1.png", {childNum=1,anchorCcp=ccp(0.5,0.5)})                
        G_addLb(getMark, ccp(G_getW(getMark)/2,G_getH(getMark)/2), getlocal("activity_hadReward"), G_getLS(20, 18), {childNum=2,anchorCcp = ccp(0.5, 0.5)})
    end
    if idx+1 < #warTaleVoApi:getCfg().Det[self.dataTb.taleType] then
        G_addSp(cell, ccp((self.dialogWidth)/2+28,0), "warTale_saArrow.png", {anchorCcp=ccp(0.5,0), childNum=2})
    end
    G_addLb(cellBg, ccp(15,G_getH(cellBg)-15), getlocal("warTale_lb12",{warTaleVoApi:getSubScore(self.dataTb.taleType),cfg.need}), G_getLS(20, 18), {childNum=4,anchorCcp = ccp(0, 0.5), fColor = ccc3(45,39,31)})

    local startPosX = G_getW(cellBg)/2 - (#FormatItem(cfg.r)*80-10)/2
    for k, v in pairs(FormatItem(cfg.r)) do
        G_addItem(cellBg, self.layerNum, ccp(startPosX+80*(k-1)+35,52),75, v, {anchorCcp=ccp(0.5,0.5),touchNum=3,childNum=1,isShowNum=true})
    end
end

function warTaleSubTaleAwardSD:selfAddTV(parent, posTb, layerNum, sizeMake, callFun, moveFun, cellH, len, ptb)
    ptb = ptb or {}
    local childNum=ptb.childNum or 1-- 加载层级
    local getCellHFun=ptb.getCellHFun--动态获取cellH
    local getLenFun=ptb.getLenFun --动态获取tv数量
    local touchNum = ptb.touchNum or 3
    local anchorPoint = ptb.anchorPoint or ccp(0, 0)
    
    local function callBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return self.tvLen
        elseif fn=="tableCellSizeForIndex" then
            if getCellHFun then
                cellH=getCellHFun(idx)
            end
            return  CCSizeMake(G_VisibleSizeWidth,cellH)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            if getCellHFun then
                cellH=getCellHFun(idx)
            end
            callFun(cell, idx, cellH)

            return cell
        elseif fn=="ccTouchBegan" then
            moveFun(false)
            return true
        elseif fn=="ccTouchMoved" then
            if self.tv and self.tv:getRecordPoint().y > 30 then
                local rcpoint = self.tv:getRecordPoint()
                local insertCount = 0
                for i = 1, 1, 1 do
                    if self.tvLen < self.totalLen then
                        self.tvLen = self.tvLen + 1
                        self.tv:insertCellAtIndex(self.tvLen-1)
                        insertCount = insertCount + 1
                    end
                end
                if insertCount > 0 then
                    rcpoint.y = rcpoint.y - self.tvCellH * insertCount
                    self.tv:recoverToRecordPoint(rcpoint)
                end
            end
        elseif fn=="ccTouchEnded"  then
            if self.tv and self.tv:getRecordPoint().y > 30 then
                local rcpoint = self.tv:getRecordPoint()
                local insertNum = 6
                local insertCount = 0
                for i = 1, insertNum, 1 do
                    if self.tvLen < self.totalLen then
                        self.tvLen = self.tvLen + 1
                        self.tv:insertCellAtIndex(self.tvLen-1)
                        insertCount = insertCount + 1
                    end
                end
                if insertCount > 0 then
                    rcpoint.y = rcpoint.y - self.tvCellH * insertCount
                    self.tv:recoverToRecordPoint(rcpoint)
                end
            end
        end
    end
    local hd = LuaEventHandler:createHandler(callBack)
    tv = LuaCCTableView:createWithEventHandler(hd, sizeMake, nil)
    tv:setAnchorPoint(anchorPoint)
    tv:setPosition(posTb)
    parent:addChild(tv,childNum)

    if layerNum then
        local priority = ptb.priority or (-(layerNum - 1) * 20 - touchNum)
        tv:setMaxDisToBottomOrTop(120)
        tv:setTableViewTouchPriority(priority)
    end

    return tv
end