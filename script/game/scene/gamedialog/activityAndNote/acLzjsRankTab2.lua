-- 端午节活动 龙舟竞赛 军团排行榜
acLzjsRankTab2=commonDialog:new()

function acLzjsRankTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acLzjsRankTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    local stageIndex = self.parent.selectStage
    self.rankData_alliance = acLzjsVoApi:getAllianceRankInfo(stageIndex)

    self:initTableView()
    
    return self.bgLayer
end

function acLzjsRankTab2:initTableView()
    local topLbH = 40
    local topH = 430 + topLbH
    -- 排行榜标题
    local titelLbY = G_SH - 430 - topLbH/2
    -- 名次
    local rankNumLb = G_addLb(self.bgLayer, ccp(58, titelLbY), getlocal("alliance_scene_rank"), G_getLS(20,18), {anchorCcp=ccp(0.5, 0.5)})

    -- 名字
    local nameLb = G_addLb(self.bgLayer, ccp(G_SW/2 - 30, titelLbY), getlocal("ac_wsjkh_tab3_lb1"), G_getLS(20,18), {anchorCcp=ccp(0.5, 0.5)})

    -- 积分
    local scoreLb = G_addLb(self.bgLayer, ccp(513, titelLbY), getlocal("serverwar_point"), G_getLS(20,18), {anchorCcp=ccp(0.5, 0.5)})

    -- tv
    self.cellHight = 110
    local tvY = 180
    local tvH = G_SH-topH-tvY
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_SW, tvH), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(ccp(0, tvY))
    self.tv:setMaxDisToBottomOrTop(80)
    self.bgLayer:addChild(self.tv, 1)

    self.noDataLb = G_addLb(self.bgLayer, ccp(G_SW/2, tvY + tvH/2), getlocal("platWar_noRecord"), G_getLS(20,18), {anchorCcp=ccp(0.5, 0.5)})
    self.noDataLb:setVisible(SizeOfTable(self.rankData_alliance) <= 0)
end

function acLzjsRankTab2:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
		return #self.rankData_alliance
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize = CCSizeMake(G_SW,self.cellHight)
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local rIndex = idx + 1

        local rInfo = self.rankData_alliance[rIndex]
        local aid = rInfo[2] -- 军团id
        local nameStr = rInfo[3] -- 军团名字
        local contributeNum = rInfo and rInfo[4] or 0 -- 积分值

        -- 背景
        local bgStr = "ac_bbw_rank_bkg"..rIndex..".png"
        if idx >= 3 then
            bgStr = "ac_bbw_rank_bkg4.png"
        end
        local cellBkg
        if idx < 3 then 
            cellBkg = G_addSp(cell, ccp(G_SW/2, self.cellHight), bgStr, {anchorCcp=ccp(0.5, 1)})
        else 
            cellBkg = G_addScale9Sp(cell, ccp(G_SW/2, self.cellHight), bgStr, CCRect(14,14,1,1), CCSizeMake(613, self.cellHight-10), {anchorCcp=ccp(0.5, 1), childNum=1})
        end

        -- 排名值
        local rankSpX = 45
        local rankSpY = G_getH(cellBkg)/2
        if rIndex >= 1 and rIndex <= 3 then
            local rankicon = "common_rank"..rIndex.."Icon.png"
            local rankNumIcon = G_addSp(cellBkg, ccp(rankSpX, rankSpY), rankicon, {anchorCcp=ccp(0.5, 0.5)})
        else
            local numBg = G_addSp(cellBkg, ccp(rankSpX, rankSpY), "common_rank4Icon.png", {anchorCcp=ccp(0.5, 0.5)})
            G_addWrapLb(numBg, getCenterPoint(numBg), rIndex, 20, 60, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
        end

        -- 军团名字
        local nameLb = G_addWrapLb(cellBkg, ccp(G_getW(cellBkg)/2 - 30, G_getH(cellBkg)/2), nameStr, G_getLS(20, 18), 230, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
    
        -- 贡献值
        local valueLb = G_addLb(cellBkg, ccp(500, G_getH(cellBkg)/2), FormatNumber(contributeNum), G_getLS(20,18), {anchorCcp=ccp(0.5, 0.5)})
		
        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end

function acLzjsRankTab2:updateUI()
    local acVo = acLzjsVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then
        else
            if G_checkCanRrefreshAfterRequest(self, {layerType="CCLayer"}) == true then
                if self and self.tv and self.parent and self.parent.selectStage then
                    local stageIndex = self.parent.selectStage
                    self.rankData_alliance = acLzjsVoApi:getAllianceRankInfo(stageIndex)
                    self.noDataLb:setVisible(#self.rankData_alliance <= 0)
                    self.tv:reloadData()
                end
            end
        end
    end
end

function acLzjsRankTab2:dispose()
    self.tvW = nil
    self.tvH = nil
    self.tv = nil
    self.btnBg = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
