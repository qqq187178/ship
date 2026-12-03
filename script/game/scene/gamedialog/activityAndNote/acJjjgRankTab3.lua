-- 集结进攻 幸运榜
acJjjgRankTab3=commonDialog:new()

function acJjjgRankTab3:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acJjjgRankTab3:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self.rankData = {}

    self:initTableView()

    return self.bgLayer
end

function acJjjgRankTab3:initTableView()
    -- tv
    local tvY = 10
    local tvH = G_SH - tvY - 355

    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(tvCallBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW, tvH),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(0,tvY))
    self.bgLayer:addChild(self.tv,3)

    -- 没有排行数据的提示
    self.noDataLb = G_addLb(self.bgLayer, ccp(G_SW/2, tvY+tvH/2), getlocal("platWar_noRecord"), G_getLS(20,18), {anchorCcp=ccp(0.5, 0.5)})
    self.noDataLb:setVisible(false)
    if SizeOfTable(self.rankData) <= 0 then
        self.noDataLb:setVisible(true)
    end
end

function acJjjgRankTab3:eventHandler(handler,fn,idx,cel)
    local cellH=135
    if fn=="numberOfCellsInTableView" then
        return #self.rankData
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(G_SW, cellH)
    elseif fn=="tableCellAtIndex" then

        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellIdx = idx + 1
        local cellData = self.rankData[cellIdx]
        local lbX = 135
        local lbSize = G_getLS(20, 18)
        local lbW = 475

        if cellData then
            -- 背景
            local cellBkg = G_addScale9Sp(cell, ccp(G_SW/2, cellH), "bagItemBg2.png", CCRect(285, 100, 10, 5), CCSizeMake(G_SW-20, 130), {anchorCcp=ccp(0.5, 1), childNum=1})
            G_addSp(cellBkg, ccp(G_getW(cellBkg),0), "bagItemBg3.png", {anchorCcp=ccp(1,0), childNum=0})
    
            local bgHeight = G_getH(cellBkg)
    
            -- 头像
            local params = {}
            params.posX = 10
            params.posY = bgHeight/2+50
            params.headWidth = 100
            params.parent = cellBkg
            params.pic = cellData[5]
            params.border = cellData[6]
            params.add = cellData[7]
            G_addPhotoCommon(params)

            -- 区服、玩家名字
            local serName = GetServerNameByID(cellData[1], true) --服务器名字
            local userName = cellData[3] or "****"
            local sysName = serName.."  "..userName 
            local serNameLb = G_addLb(cellBkg, ccp(lbX, bgHeight - 33), serName, lbSize, {anchorCcp=ccp(0, 0.5), childNum=2})
            local usernameLb = G_addLb(cellBkg, ccp(serNameLb:getPositionX()+G_getW(serNameLb)+10, serNameLb:getPositionY()), userName, lbSize, {anchorCcp=ccp(0, 0.5), childNum=2})
            -- 描述
            local ts = cellData[4]
            local rd = FormatItem(cellData[9])[1]
            local descStr = getlocal("ac_jjjg_rankDesc_lucky"..(cellData[8] or 1), {userName, G_getDataTimeStr(ts), rd.name})
            local descLb = G_addWrapLb(cellBkg, ccp(lbX, serNameLb:getPositionY()-G_getH(serNameLb)/2-15), descStr, G_getLS(18, 16), lbW, {anchorCcp=ccp(0, 1), lbType="left", childNum=2})

            -- 时间
            local timeLb = G_addLb(cellBkg, ccp(G_getW(cellBkg)-10, usernameLb:getPositionY()), G_getDataTimeStr(ts), lbSize, {anchorCcp=ccp(1, 0.5), childNum=2})
        end
       
        return cell
    elseif fn=="ccTouchBegan" then
        isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end

function acJjjgRankTab3:updateUI(rankInfo)
    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == false then
        return
    end

    local vo = acJjjgVoApi:getAcVo()
    if vo ~= nil then
        if activityVoApi:isStart(vo) == false then
            if self ~= nil then
                self:close()
            end
        elseif self ~= nil then
            if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
                if rankInfo and SizeOfTable(rankInfo) > 0 then
                    self.rankData = rankInfo
                    -- self.rankData = {
                    --     {1, 1, "aaa", 167941440000, 55, "", "", 1, {p={p5681=1}}},
                    --     {2, 1, "bbb", 167941440000, 55, "", "", 2, {p={p5681=1}}},
                    --     {3, 1, "ccc", 167941440000, 55, "", "", 1, {p={p5681=1}}},
                    -- }

                    self.tv:reloadData()
                    self.noDataLb:setVisible(false)
                else
                    self.noDataLb:setVisible(true)
                end
            end
        end
    end
end

function acJjjgRankTab3:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
