-- 情报点 联盟宝箱掉落概率展示
spyAllianceBoxDisplaySD=newSmallDialog:new()

function spyAllianceBoxDisplaySD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

-- 同步其它参数 重写此方法就行
function spyAllianceBoxDisplaySD:initOtherParams(params)
    
end

function spyAllianceBoxDisplaySD:disposeOther()
end

function spyAllianceBoxDisplaySD:initContent()

    local nameLb = G_addWrapLb(self.contentBg, ccp(self.conW/2, self.conH-100), getlocal("spy_allianceBoxDisplay_desc1",{spyVoApi:getCfg("unionget")}), G_getLS(20,16), self.conW-60, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="left",lbTypeV="center"})
    
    local staticRwdTvBgSp = G_addScale9Sp(self.contentBg, ccp(self.conW*0.5, self.conH-200), "newUI_bkg6.png", CCRect(14, 14, 1, 1), CCSizeMake(self.conW-10, 28), {anchorCcp=ccp(0.5,1), childNum=1})
    
    local staticTitleBgSp = G_addSp(staticRwdTvBgSp, ccp(G_getW(staticRwdTvBgSp)*0.5,G_getH(staticRwdTvBgSp)), "newUI_titleBkg3.png", {noTouch=true,childNum=1,anchorCcp=ccp(0.5,1)})

    G_addWrapLb(staticTitleBgSp, ccp(G_getW(staticTitleBgSp)/2, G_getH(staticTitleBgSp)/2), getlocal("spy_allianceBoxDisplay_desc2"), G_getLS(20,16), G_getW(staticTitleBgSp)-60, {anchorCcp=ccp(0.5,0.5), childNum=1,lbType="center",lbTypeV="center"})

    local cfg = spyVoApi:getCfg("p1")
    self.dataList = FormatItem(cfg, nil, true)
    self.perList = spyVoApi:getCfg("boxweight")
    self.tvNum = #self.dataList
    local tvY = 10
    local tvH = G_getPy(staticRwdTvBgSp)-G_getH(staticRwdTvBgSp)-5-10
    self.cellWidth = self.conW-20
    self.cellHeight = 100
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.cellWidth, tvH),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(10,tvY)
    self.tv:setMaxDisToBottomOrTop(50)
    self.contentBg:addChild(self.tv,1)
end

function spyAllianceBoxDisplaySD:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth, self.cellHeight) 
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local function checkTvScroll()
            if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                return true
            else
                return false
            end
        end

        local cellIdx = idx + 1
        local cellData = self.dataList[cellIdx]
        if cellData then
            local cellBg = G_addScale9Sp(cell, ccp(self.cellWidth/2,self.cellHeight/2), "newUI_bkg6.png", CCRect(13, 13, 2, 2), CCSizeMake(self.cellWidth,self.cellHeight-5), {anchorCcp=ccp(0.5,0.5), childNum=1})
            local bgWidth, bgHeight = G_getW(cellBg), G_getH(cellBg)

            G_addItem(cellBg, self.layerNum, ccp(70,bgHeight/2), 80, cellData, {callFun=checkTvScroll, anchorCcp=ccp(0.5,0.5), touchNum=3, childNum=1, isShowNum=true, numSize=20, showFdj=true})

            G_addWrapLb(cellBg, ccp(120, bgHeight/2), cellData.name, G_getLS(20,16), 200, {anchorCcp=ccp(0,0.5), childNum=1,lbType="left",lbTypeV="center"})

            G_addWrapLb(cellBg, ccp(400, bgHeight/2), ((self.perList[cellIdx] or 0)*100).."%", 20, 100, {anchorCcp=ccp(0.5,0.5), childNum=1,lbType="center",lbTypeV="center"})
        end
        
        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded" then
    end
end