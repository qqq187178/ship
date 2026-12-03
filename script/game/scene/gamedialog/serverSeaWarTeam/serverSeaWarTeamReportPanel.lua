-- 海域争霸战报界面
serverSeaWarTeamReportPanel=newSmallDialog:new()

function serverSeaWarTeamReportPanel:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc;
end

function serverSeaWarTeamReportPanel:initContent()
    G_addWrapLb(self.bgLayer, ccp(5, self.conH-5), getlocal("serverSeaWarTeam_main_reportMax"), G_getLS(22,18), self.conW-10, {anchorCcp=ccp(0,0.5), childNum=9, lbType="center", fColor=G_ColorGreen})

    self.tabIdx=1
    self.rankList={1,1,1}

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.conW,self.conH-30),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(0,0)
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)
end

function serverSeaWarTeamReportPanel:eventHandler(handler,fn,idx,cel)
    local cellH=160
    if fn=="numberOfCellsInTableView" then
        return #self.rankList
    elseif fn=="tableCellSizeForIndex" then
        local ch = self.tabIdx==(idx+1) and cellH+80+80 or cellH
        return  CCSizeMake(self.conW, ch)
    elseif fn=="tableCellAtIndex" then
    
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local type=1
        local ch = self.tabIdx==(idx+1) and cellH+80+80 or cellH

        if ch>cellH then
            local bkgSp1=G_addScale9Sp(cell, ccp(5,ch-cellH), "seaWar_report_bkg"..type..type..".png", CCRect(25,9,1,1), CCSizeMake(self.conW-10, 78), {anchorCcp=ccp(0,1)} )
            local bkgSp2=G_addScale9Sp(cell, ccp(5,ch-cellH-20), "seaWar_report_bkg"..type..type..".png", CCRect(25,9,1,1), CCSizeMake(self.conW-10, 78), {anchorCcp=ccp(0,1)} )
        end

        local backSprie=G_addScale9Sp(cell, ccp(5,ch), "seaWar_report_bkg"..type..".png", CCRect(260,80,1,1), CCSizeMake(self.conW-10, cellH-2), {anchorCcp=ccp(0,1)} )

        return cell
   elseif fn=="ccTouchBegan" then
       self.isMoved=false
       return true
   elseif fn=="ccTouchMoved" then
       self.isMoved=true
   elseif fn=="ccTouchEnded"  then
       
   end
end




