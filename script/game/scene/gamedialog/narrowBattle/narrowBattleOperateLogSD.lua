-- 狭路相逢 部队操作日志小界面
narrowBattleOperateLogSD=newSmallDialog:new()

function narrowBattleOperateLogSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function narrowBattleOperateLogSD:initOtherParams(params)
    if params.logList then
        self.dataList = params.logList
    end
end

function narrowBattleOperateLogSD:initContent()
    self.cellWidth = self.conW
    self.cellHeight = 90
    self.tvNum = SizeOfTable(self.dataList)
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.conW,self.conH),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(0,0)
    self.contentBg:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(50)

    if self.tvNum <= 0 then
		G_addWrapLb(self.bgLayer, ccp(self.conW/2, self.conH/2), getlocal("platWar_noRecord"), G_t4, 350, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
	end

    self.addTableViewForbidSp = true -- 增加屏蔽层
    self.tvForbidCfg = { {self.conH, 0}, 5}
end

function narrowBattleOperateLogSD:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth, self.cellHeight)
    elseif fn=="tableCellAtIndex" then
    
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local index = idx + 1
        local cellData = self.dataList[index]

        local bkgSp=G_addScale9Sp(cell, ccp(self.cellWidth/2,self.cellHeight/2), "newUI_bkg9.png", CCRect(14,14,1,1), CCSizeMake(self.cellWidth-10, self.cellHeight-6), {anchorCcp=ccp(0.5,0.5)} )

        G_addWrapLb(bkgSp, ccp(70,G_getH(bkgSp)/2), cellData[1], G_getLS(20,16), 130, {anchorCcp=ccp(0.5,0.5), childNum=3, lbType="center", lbTypeV="center"})

        G_addWrapLb(bkgSp, ccp(190,G_getH(bkgSp)/2), getlocal("narrowBattle_operateLine1",{getlocal("narrowBattle_line"..cellData[3])}), G_getLS(20,16), 100, {anchorCcp=ccp(0.5,0.5), childNum=3, lbType="center", lbTypeV="center", fColor=G_newColorBlue1})

        G_addWrapLb(bkgSp, ccp(315,G_getH(bkgSp)/2), cellData[2], G_getLS(20,16), 130, {anchorCcp=ccp(0.5,0.5), childNum=3, lbType="center", lbTypeV="center"})

        G_addWrapLb(bkgSp, ccp(430,G_getH(bkgSp)/2), getlocal("narrowBattle_operateLine2",{getlocal("narrowBattle_line"..cellData[4])}), G_getLS(20,16), 100, {anchorCcp=ccp(0.5,0.5), childNum=3, lbType="center", lbTypeV="center", fColor=G_newColorBlue1})

        return cell
   elseif fn=="ccTouchBegan" then
       self.isMoved=false
       return true
   elseif fn=="ccTouchMoved" then
       self.isMoved=true
   elseif fn=="ccTouchEnded"  then
       
   end
end




