
-- 海域争霸 战报列表
serverSeaWarTeamReportDialog=commonDialog:new()

function serverSeaWarTeamReportDialog:new(data)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dataList = data

    G_ap("public/serverSeaWarTeam/serverSeaWarTeamImage2")
    G_ap("public/serverSeaWarTeam/serverSeaWarTeamImage4")

    return nc
end

function serverSeaWarTeamReportDialog:initTableView()

	if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    end
    
    self.panelLineBg:setVisible(false)

    local posY1,posY2 = 90, 0
    self.cellWidth = G_VisibleSizeWidth
    self.cellHeight = 166
    self.tvNum = SizeOfTable(self.dataList)
    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd=LuaEventHandler:createHandler(tvCallBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.cellWidth,G_VisibleSizeHeight-posY1-posY2),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(ccp(0,posY2))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(50)

    if self.tvNum <= 0 then
        G_addWrapLb(self.bgLayer, ccp(G_SW/2,G_SH/2), getlocal("serverWarLocal_noData"), G_t4, 400, {anchorCcp=ccp(0.5,0.5), childNum=3, lbType="center", lbTypeV="center"})
    end
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function serverSeaWarTeamReportDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth,self.cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local index = idx+1
        local cellData = self.dataList[index]
        if cellData then

            local function cellClick(hd,fn,idx)
                if self.tv and self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                    if G_checkClickEnable() == false then
                        do return end
                    else
                        base.setWaitTime = G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    serverSeaWarTeamVoApi:showReportDetailSD(self.layerNum+1,cellData.zoneid,cellData.aid,cellData.build,cellData.tType)
                end
            end
            local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("seaWar_reportCell"..cellData.tType..".png",CCRect(14, 14, 2, 2),cellClick)
            backSprie:setAnchorPoint(ccp(0.5,0.5))
            backSprie:setIsSallow(false)
            backSprie:setTouchPriority(-(self.layerNum-1)*20-3)
            backSprie:setPosition(self.cellWidth/2,self.cellHeight/2)
            cell:addChild(backSprie)

            local bgWidth = backSprie:getContentSize().width
            local bgHeight = backSprie:getContentSize().height

            local buildSp = serverSeaWarTeamVoApi:getBuildSp(cellData.build)
            buildSp:setPosition(65,(bgHeight-40)/2)
            -- buildSp:setScale(105/buildSp:getContentSize().height)

            local buildCfg = serverSeaWarTeamVoApi:getBuildCfg(cellData.build)
            if buildCfg.bType == 1 then
                buildSp:setScale(0.32)
            elseif buildCfg.bType == 2 then
                buildSp:setScale(0.45)
            elseif buildCfg.bType == 3 then
                buildSp:setScale(0.38)
            end
            backSprie:addChild(buildSp)

            G_addSp(backSprie, ccp(bgWidth-10,G_getPy(buildSp)), "newUI_goto.png", {scale=1.4,anchorCcp=ccp(1,0.5), childNum=3})

            G_addWrapLb(backSprie, ccp(bgWidth-10,bgHeight-20), G_getDateStr(cellData.time,true,false), 22, 500, {anchorCcp=ccp(1,0.5), childNum=3, lbType="right", lbTypeV="center"})

            local nameLb = G_addWrapLb(backSprie, ccp(135,G_getPy(buildSp)+G_getH(buildSp)/2*buildSp:getScale()), getlocal("serverSeaWarTeam_reportKill",{serverSeaWarTeamVoApi:getBuildName(cellData.build),cellData.name}), G_getLS(22,18), 400, {anchorCcp=ccp(0,1), childNum=3, lbType="left", lbTypeV="top"})
            G_addWrapLb(backSprie, ccp(G_getPx(nameLb),G_getPy(buildSp)-G_getH(buildSp)/2*buildSp:getScale()+5), getlocal("invader_alliance_score").."+"..cellData.score, G_getLS(22,18), 400, {anchorCcp=ccp(0,0), childNum=3, lbType="left", lbTypeV="bottom"})
        end
        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    end
end


function serverSeaWarTeamReportDialog:dispose()

	if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

    G_rp("public/serverSeaWarTeam/serverSeaWarTeamImage2")
    G_rp("public/serverSeaWarTeam/serverSeaWarTeamImage4")
end
