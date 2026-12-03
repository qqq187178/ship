-- 王者之争 商店第三页 排行奖励
kingBattleShopDialogTab2={}
function kingBattleShopDialogTab2:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    G_ap("public/acBbw/acBbwImages2021")
    G_ap("public/seaDrillWar/seaDrillWar")
    G_ap("boatImage/newUI2/newUI_iconFlicker")
	return nc
end

function kingBattleShopDialogTab2:init(layerNum,parent)
	self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent
	self:initTabLayer()
	return self.bgLayer
end

function kingBattleShopDialogTab2:initTabLayer()
    G_addWrapLb(self.bgLayer, ccp(G_SW/2, G_SH-155), getlocal("kingBattle_rankRewardTopDesc"), G_getLS(22,18), G_SW-50, {anchorCcp=ccp(0.5,1), childNum=1, lbType="center", lbTypeV="top"})
    
    self.cellWidth = G_SW
    self.cellHeight = 115
    self.dataList = kingBattleVoApi:getActiveCfg("rankRewardList")
    self.tvNum = #self.dataList
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.cellWidth, G_SH-390),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(0,10)
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(50)
end

function kingBattleShopDialogTab2:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.cellWidth, self.cellHeight)
    elseif fn=="tableCellAtIndex" then
    
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellIdx = idx + 1
        local cellData = self.dataList[cellIdx]
        local cellBg = G_addSp(cell, ccp(self.cellWidth/2, self.cellHeight/2), "ac_bbw_rank_bkg4.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})
        local bgWidth,bgHeight = G_getW(cellBg), G_getH(cellBg)
        if cellIdx < 4 then
            G_addSp(cellBg,ccp(0,bgHeight/2),"seaDrillWar_rank"..cellData.rank[1]..".png",{anchorCcp=ccp(0,0.5), childNum=1})
        else
            local rankStr = ""
            if cellData.rank[1] == cellData.rank[2] then
                rankStr = cellData.rank[1]
            else
                rankStr = getlocal("local_war_time",{cellData.rank[1],cellData.rank[2]})
            end
            G_addWrapLb(cellBg, ccp(60-17, bgHeight/2+5), rankStr, 20, 70, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
        end

        local posX = 100
        local itemWidth = 75
        local rwdTb = FormatItem(cellData.r, nil, true)
        for k,v in pairs(rwdTb) do
            G_addItem(cellBg, self.layerNum, ccp(posX,bgHeight/2), itemWidth, v, {showFdj=v.type=="p", touchNum=2,isShowNum=true,anchorCcp=ccp(0,0.5)})
            
            if v.isflash ~= nil then
                G_addRectFlicker3(cellBg,v.isflash,itemWidth,itemWidth,ccp(posX+itemWidth/2,bgHeight/2),5)
            end

            posX = posX + itemWidth + 10
        end

        return cell
   elseif fn=="ccTouchBegan" then
       return true
   elseif fn=="ccTouchMoved" then
   elseif fn=="ccTouchEnded"  then
   end
end

function kingBattleShopDialogTab2:refreshTv(recordPos)
    if self.parent and self.parent:checkCanRefresh() == true then
        G_showLoginLoading()
        if self.tv then
            local recordPoint = self.tv:getRecordPoint()
            self.tv:reloadData()
            if recordPos == true then
                self.tv:recoverToRecordPoint(recordPoint)
            end
        end
        G_cancleLoginLoading()
    end
end

function kingBattleShopDialogTab2:dispose()

	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end

	self = nil

    G_rp("public/acBbw/acBbwImages2021")
    G_rp("public/seaDrillWar/seaDrillWar")
    G_rp("boatImage/newUI2/newUI_iconFlicker")
end
