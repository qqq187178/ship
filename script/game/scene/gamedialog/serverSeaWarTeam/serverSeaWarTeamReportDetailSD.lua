-- 海域争霸战报界面
serverSeaWarTeamReportDetailSD=newSmallDialog:new()

function serverSeaWarTeamReportDetailSD:new(data,tType)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dataList = data
    nc.tType = tType

    return nc
end

function serverSeaWarTeamReportDetailSD:initContent()
    self.cellWidth = self.conW
    self.cellHeight = 106
    self.tvNum = SizeOfTable(self.dataList)
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.conW,self.conH),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(0,0)
    self.contentBg:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(50)
end

function serverSeaWarTeamReportDetailSD:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth, self.cellHeight)
    elseif fn=="tableCellAtIndex" then
    
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local index = idx + 1
        local cellData = self.dataList[index]

        local bkgSp=G_addScale9Sp(cell, ccp(self.cellWidth/2,self.cellHeight/2), "seaWar_reportBg"..self.tType..".png", CCRect(25,9,1,1), CCSizeMake(self.cellWidth-10, self.cellHeight-6), {anchorCcp=ccp(0.5,0.5)} )

        local params = {}
        params.headWidth = 80
        params.posX = 25
        params.posY = G_getH(bkgSp)-10
        params.parent = bkgSp
        params.pic = cellData[4]
        params.border = cellData[5] or ""
        params.add = cellData[6] or ""
        G_addPhotoCommon(params)

        local userNameLb = G_addWrapLb(bkgSp, ccp(params.posX*1.5+params.headWidth,params.posY), cellData[3], G_getLS(22,18), 200, {anchorCcp=ccp(0,1), childNum=3, lbType="left", lbTypeV="top"})
        local userLvLb = G_addWrapLb(bkgSp, ccp(params.posX*1.5+params.headWidth,params.posY-params.headWidth), G_LV()..cellData[2], G_getLS(22,18), 200, {anchorCcp=ccp(0,0), childNum=3, lbType="left", lbTypeV="bottom"})

        local aScoreFontLb = G_addLb(bkgSp, ccp(G_getW(bkgSp)-100, G_getH(bkgSp)/2+25), getlocal("invader_alliance_score"), G_getLS(22,18), {anchorCcp=ccp(1,0.5)})
        G_addLb(bkgSp, ccp(G_getPx(aScoreFontLb), G_getPy(aScoreFontLb)), "+"..cellData[9], G_getLS(22,18), {anchorCcp=ccp(0,0.5)})
        
        local pScoreFontLb = G_addLb(bkgSp, ccp(G_getPx(aScoreFontLb),G_getH(bkgSp)/2-20), getlocal("ac_jtkcd_lb2",{""}), G_getLS(22,18), {anchorCcp=ccp(1,0.5)})
        G_addLb(bkgSp, ccp(G_getPx(aScoreFontLb), G_getPy(pScoreFontLb)), "+"..cellData[8], G_getLS(22,18), {anchorCcp=ccp(0,0.5)})

        return cell
   elseif fn=="ccTouchBegan" then
       self.isMoved=false
       return true
   elseif fn=="ccTouchMoved" then
       self.isMoved=true
   elseif fn=="ccTouchEnded"  then
       
   end
end




