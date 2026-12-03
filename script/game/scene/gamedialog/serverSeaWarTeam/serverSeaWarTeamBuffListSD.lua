-- 海域争霸所有buff展示
serverSeaWarTeamBuffListSD=newSmallDialog:new()

function serverSeaWarTeamBuffListSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/serverSeaWarTeam/serverSeaWarTeamImage2")
    return nc
end

function serverSeaWarTeamBuffListSD:disposeOther()
    base:removeFromNeedRefresh(self)
    G_rp("public/serverSeaWarTeam/serverSeaWarTeamImage2")
end

function serverSeaWarTeamBuffListSD:initData()
    self.dataList = {}
    local tmp = serverSeaWarTeamVoApi:getCurBuffList()
    for k,v in pairs(tmp) do
        local vo = {}
        vo.key = k
        vo.str = serverSeaWarTeamVoApi:getBuffDescStr(k, {buildKey=v[2]})
        local et = serverSeaWarTeamVoApi:getBuffEndTime(k, v[1])
        if et then
            vo.et = et
        end
        table.insert(self.dataList, vo)
    end
end

function serverSeaWarTeamBuffListSD:initContent()
    self:initData()
    self.cellWidth = self.conW
    self.cellHeight = G_getLS(106, 126)
    self.tvNum = SizeOfTable(self.dataList)
    self.buffLbList = {}
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.conW,self.conH-10),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(0,5)
    self.contentBg:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(50)

    if self.tvNum <= 0 then
        G_addWrapLb(self.contentBg, ccp(self.conW/2,self.conH/2), getlocal("serverSeaWarTeam_noBuffPrompt"), G_t4, 400, {anchorCcp=ccp(0.5,0.5), childNum=3, lbType="center", lbTypeV="center"})
    end

    base:addNeedRefresh(self)
end

function serverSeaWarTeamBuffListSD:tick()
    for k,v in pairs(self.buffLbList) do
        if v.timeLb then
            local cellData = self.dataList[k]
            if cellData.et then
                local leftTime = cellData.et - base.serverTime
                local timeStr = ""
                if leftTime <= 0 then
                    timeStr = getlocal("serverSeaWarTeam_buffEnd")
                    v:setColor(G_ColorGray)
                    v.timeLb:setColor(G_ColorRed)
                else
                    timeStr = GetTimeStrForFleetSlot(leftTime)
                end
                v.timeLb:setString(timeStr)
            end
        end
    end
end

function serverSeaWarTeamBuffListSD:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth, self.cellHeight)
    elseif fn=="tableCellAtIndex" then
    
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local index = idx + 1
        local cellData = self.dataList[index]

        local bkgSp=G_addScale9Sp(cell, ccp(self.cellWidth/2,self.cellHeight/2), "seaWar_reportBg1.png", CCRect(25,9,1,1), CCSizeMake(self.cellWidth-15, self.cellHeight-6), {anchorCcp=ccp(0.5,0.5)} )

        local iconPic, iconBgPic = serverSeaWarTeamVoApi:getBuffIconPic(cellData.key)
        if iconPic then
            G_addSp(bkgSp, ccp(50, G_getH(bkgSp)/2+5), iconPic, {scale=0.7, anchorCcp=ccp(0.5,0.5), childNum=3})
        end
        if iconBgPic then
            G_addSp(bkgSp, ccp(50, G_getH(bkgSp)/2+5), iconBgPic, {scale=0.75, anchorCcp=ccp(0.5,0.5), childNum=2})
        end

        local buffLb = G_addWrapLb(bkgSp, ccp(100,G_getH(bkgSp)/2), cellData.str, G_getLS(20,16), 400, {fColor=G_subTabTitleColorSelected,anchorCcp=ccp(0,0.5), childNum=3, lbType="left", lbTypeV="center"})
        
        local timeStr = ""
        if cellData.et == nil then
            timeStr = getlocal("foreverTime")
        end
        
        local blackBgSp = G_addSp(bkgSp, ccp(50,G_getH(bkgSp)/2-35), "seaWar_main_lbBkg.png", {anchorCcp=ccp(0.5,0.5), childNum=3})
        blackBgSp:setScaleX(0.85)
        local timeLb = G_addWrapLb(bkgSp, ccp(50,G_getH(bkgSp)/2-35), timeStr, G_getLS(20,16), 100, {fColor=G_ownedColor ,anchorCcp=ccp(0.5,0.5), childNum=4, lbType="center", lbTypeV="center"})
        if cellData.et then
            buffLb.timeLb = timeLb
        end

        table.insert(self.buffLbList, buffLb)

        return cell
   elseif fn=="ccTouchBegan" then
       self.isMoved=false
       return true
   elseif fn=="ccTouchMoved" then
       self.isMoved=true
   elseif fn=="ccTouchEnded"  then
       
   end
end


