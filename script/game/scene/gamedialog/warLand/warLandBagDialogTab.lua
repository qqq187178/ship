-- 战地孤岛 仓库界面 页签 1=仓库 2=图鉴 
warLandBagDialogTab={}

function warLandBagDialogTab:new(tabType)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.tabType = tabType -- 1=仓库 2=图鉴 

	return nc
end

function warLandBagDialogTab:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent

	self:initContent()

	return self.bgLayer
end

function warLandBagDialogTab:initContent()
	
    local tvHeight = G_SH - 160
    self.dataList = self.tabType == 1 and warLandVoApi:getBagList() or warLandVoApi:getBookList()
    local rowNum = 4
    local cellWidth, cellHeight = G_SW, 205
    self.cellNum = math.ceil((#self.dataList)/rowNum)
    local posXTb = G_getIconSequencePosx(2, (G_SW-16)/rowNum, G_SW/2, rowNum)
    -- 显示部队列表
    local function showStoneTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return self.cellNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(cellWidth, cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local function checkTvScroll()
                if self.listTv and self.listTv:getScrollEnable()==true and self.listTv:getIsScrolled()==false then
                    return true
                else
                    return false
                end
            end

            local function clickBuildHandler(p1,p2,tag)
                if checkTvScroll() == false then
                    do return end
                end
                if not G_checkClickEnable() then
                    do return end
                else
                    base.setWaitTime = G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)

                local cellData = self.dataList[tag]
                if cellData then
                    local buildKey = cellData.buildKey
                    warLandVoApi:showBuildDetailSD(self.layerNum+1,self.parent,1,buildKey,nil,self.tabType)
                end
            end
            
            for i = 1, rowNum, 1 do
                local cellIdx = idx*rowNum + i
                local cellData = self.dataList[cellIdx]
                if cellData then
                    local buildKey = cellData.buildKey
                    local cfg = warLandVoApi:getBuildCfg(buildKey)
                    if cfg then
                        
                        local cellBgSp = G_addSp(cell, ccp(posXTb[i],cellHeight/2), "warLand_buildCellBg.png", {anchorCcp=ccp(0.5,0.5), childNum=1, tag=cellIdx, layerNum=self.layerNum, touchNum=3, callFun=clickBuildHandler})

                        local buildIconSp = G_addSp(cellBgSp, ccp(G_getW(cellBgSp)/2, 80), warLandVoApi:getBuildIconPic(buildKey), {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1, scale=0.9})

                        G_addSp(cellBgSp, ccp(G_getW(cellBgSp)/2, 80), warLandVoApi:getBuildIconBgPic(buildKey), {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=0, scale=0.9})

                        local lvBgSp = G_addSp(cellBgSp, ccp(G_getPx(buildIconSp)+30, G_getPy(buildIconSp)-30), "warLand_levelBg.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=2})

                        G_addWrapLb(lvBgSp, ccp(G_getW(lvBgSp)/2,G_getH(lvBgSp)/2), warLandVoApi:getBuildLv(buildKey), 19, G_getW(lvBgSp), {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

                        G_addWrapLb(cellBgSp, ccp(G_getW(cellBgSp)/2, G_getH(cellBgSp)-30), warLandVoApi:getBuildNameStr(buildKey), G_getLS(20,16), 130, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

                        if cellData.num then
                            G_addLb(cellBgSp, ccp(G_getW(cellBgSp)/2, 15), getlocal("aiTroops_lb27",{cellData.num}), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5), childNum=1, fColor=G_newGoldColor})
                        end

                        if self.tabType == 2 then
                            
                            if warLandVoApi:checkBuildIsOwn(buildKey) == false then
                                G_addScale9Sp(cellBgSp, ccp(G_getW(cellBgSp)/2, 0), "BlackBg.png",CCRect(2, 2, 2, 2), CCSizeMake(G_getW(cellBgSp), G_getH(cellBgSp)), {anchorCcp=ccp(0.5,0), childNum=10, opacity=125})

                                G_addSp(cellBgSp, ccp(G_getW(cellBgSp)/2, G_getH(cellBgSp)/2-5), "newUI_lock2.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=11})
                            end
                            
                        end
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
    local hd1= LuaEventHandler:createHandler(showStoneTvCallBack)
    self.listTv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(cellWidth,tvHeight),nil)
    self.listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.listTv:setAnchorPoint(ccp(0,0))
    self.listTv:setPosition(0,0)
    self.listTv:setMaxDisToBottomOrTop(50)
    self.bgLayer:addChild(self.listTv)
    
end

function warLandBagDialogTab:refreshTv()
    self.dataList = self.tabType == 1 and warLandVoApi:getBagList() or warLandVoApi:getBookList()
    local rowNum = 4
    self.cellNum = math.ceil((#self.dataList)/rowNum)

    -- local recordPoint=self.listTv:getRecordPoint()
    self.listTv:reloadData()
    -- self.listTv:recoverToRecordPoint(recordPoint)
end

function warLandBagDialogTab:dispose()
	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end
	self = nil
end