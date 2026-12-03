
-- 王者之争 3v3 战斗记录界面 
trioWarRecordDialog=commonDialog:new()

function trioWarRecordDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.dataList = trioWarVoApi:getRecordList()

    G_ap("public/tradeWar/tradeWarReportImage")
    return nc
end

function trioWarRecordDialog:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
    G_rp("public/tradeWar/tradeWarReportImage")
end

function trioWarRecordDialog:resetTab()
    for k,v in pairs(self.allTabs) do
        v:removeFromParentAndCleanup(true)
    end
    self.panelLineBg:setVisible(false)
end

function trioWarRecordDialog:initTableView()
    self.cellWidth = G_SW
    self.cellHeight = 115
    self.tvNum = SizeOfTable(self.dataList)
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.cellWidth, G_SH-150),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(0,60)
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(50)

    if self.tvNum <= 0 then
        G_addWrapLb(self.bgLayer, ccp(G_SW/2,G_SH/2), getlocal("platWar_noRecord"), G_t4, 300, {anchorCcp = ccp(0.5, 0.5), lbType = "center", lbTypeV = "center"})
    end
end

function trioWarRecordDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.cellWidth, self.cellHeight)
    elseif fn=="tableCellAtIndex" then
    
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellIdx = idx + 1
        local cellData = self.dataList[cellIdx]

        if cellData then
        
            local bgPic = "tradeWar_reportRead_"..trioWarVoApi:getRecordIsRead(cellData)..".png"
        
            local cellBg
            local function clickHandler()
                if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                    if G_checkClickEnable()==false then
                        do return end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)

                    trioWarVoApi:setRecordIsRead(cellData)
        
                    if G_isNull(cellBg) == false then
                        G_changeSprite(cellBg, "tradeWar_reportRead_1.png")
                    end

                    trioWarVoApi:showBattleResultSD(self.layerNum+1,self,cellData)
                end
            end
            cellBg = G_addSp(cell, ccp(self.cellWidth/2, self.cellHeight/2), bgPic, {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})
            local touchSp = G_addSp(cellBg, getCenterPoint(cellBg), bgPic, {layerNum=self.layerNum, touchNum=3, callFun=clickHandler, anchorCcp=ccp(0.5, 0.5), childNum=1})
            touchSp:setVisible(false)
            
            local bgWidth, bgHeight = G_getW(cellBg), G_getH(cellBg)
            
            G_addSp(cellBg, ccp(bgWidth-60, bgHeight/2), "tradeWar_reportResult_"..cellData.win..".png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})
        
            local timeLb = G_addWrapLb(cellBg, ccp(110, bgHeight/2+5), G_getDateStr(cellData.time,true,false), G_getLS(20, 16), 370, {anchorCcp=ccp(0, 0), lbType="left",lbTypeV="center"})
        
            local descStr = getlocal("trioWar_recordDesc"..cellData.rType,{cellData.enemyName})
            local descLb = G_addWrapLb(cellBg, ccp(G_getPx(timeLb), bgHeight/2-5), descStr, G_getLS(20, 16), 450, {anchorCcp=ccp(0, 1), lbType="left",lbTypeV="center"})

        end

        return cell
   elseif fn=="ccTouchBegan" then
       return true
   elseif fn=="ccTouchMoved" then
   elseif fn=="ccTouchEnded"  then
   end
end
