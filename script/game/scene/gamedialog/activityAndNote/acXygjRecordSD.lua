
-- 携友共进 开奖记录小界面
acXygjRecordSD=newSmallDialog:new()

function acXygjRecordSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self


    return nc
end

function acXygjRecordSD:dispose( ... )

end

function acXygjRecordSD:initOtherParams(params)
    if params and params.xygjLog then
        self.logList = params.xygjLog
    end
end

function acXygjRecordSD:initContent()

    local bgWidth = self.contentBg:getContentSize().width
    local bgHeight = self.contentBg:getContentSize().height

    local cellWidth = bgWidth
    local cellHeight = 100
    local dataList = self.logList
    local cellNum = SizeOfTable(dataList)

    local posY = bgHeight - 35
    local posTb = {ccp(70,posY), ccp(200,posY), ccp(400,posY)}
    G_addWrapLb(self.contentBg, posTb[1], getlocal("alliance_event_time"), G_getLS(22, 18), 120, {anchorCcp = ccp(0.5, 0.5), fColor = G_newGuideFontColor, lbType = "center", lbTypeV = "center"})
    G_addWrapLb(self.contentBg, posTb[2], getlocal("acXygj_recordType"), G_getLS(22, 18), 120, {anchorCcp = ccp(0.5, 0.5), fColor = G_newGuideFontColor, lbType = "center", lbTypeV = "center"})
    G_addWrapLb(self.contentBg, posTb[3], getlocal("award"), G_getLS(22, 18), 120, {anchorCcp = ccp(0.5, 0.5), fColor = G_newGuideFontColor, lbType = "center", lbTypeV = "center"})
    
    local listTv
    -- 显示部队列表
    local function showStoneTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(cellWidth,cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local index = idx + 1
            local cellData = dataList[index]
            if cellData then
                local bkg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png",CCRect(9, 9, 2, 2),function()end)
                bkg:setContentSize(CCSizeMake(bgWidth-15, cellHeight-6))
                bkg:setPosition(bgWidth/2, cellHeight/2)
                cell:addChild(bkg)

                G_addWrapLb(bkg, ccp(posTb[1].x,G_getH(bkg)/2), G_getDateStr(cellData[1],false,false), G_getLS(20, 16), 120, {anchorCcp = ccp(0.5, 0.5), fColor = G_ColorWhite, lbType = "center", lbTypeV = "center"})
                G_addWrapLb(bkg, ccp(posTb[2].x-5,G_getH(bkg)/2), cellData[2]==1 and getlocal("acXygj_job1") or getlocal("acXygj_job2"), G_getLS(20, 16), 120, {anchorCcp = ccp(0.5, 0.5), fColor = G_ColorWhite, lbType = "center", lbTypeV = "center"})

                if type(cellData[3]) == "table" then
                    local rwdTb = {}
                    for k, v in pairs(cellData[3]) do
                        local rwd = FormatItem(v,nil,true)[1]
                        table.insert(rwdTb, rwd)
                    end
                    local posXTb = G_getIconSequencePosx(2,65,posTb[3].x-15,#rwdTb)
                    for k, v in pairs(rwdTb) do
                        local itemIconSp,itemIconScale = G_addItem(bkg, self.layerNum, ccp(posXTb[k],G_getH(bkg)/2), 60, v, {anchorCcp=ccp(0.5,0.5),touchNum=3,isShowNum=true})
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
    listTv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(cellWidth,self.contentBg:getContentSize().height-70-5),nil)
    listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    listTv:setAnchorPoint(ccp(0,0))
    listTv:setPosition(ccp(0,5))
    listTv:setMaxDisToBottomOrTop(50)
    self.contentBg:addChild(listTv)

    if cellNum <= 0 then
        G_addWrapLb(self.contentBg, ccp(cellWidth/2,(self.contentBg:getContentSize().height-70)/2), getlocal("platWar_noRecord"), G_t5, 300, {anchorCcp = ccp(0.5, 0.5), lbType = "center", lbTypeV = "center"})
    end

end




