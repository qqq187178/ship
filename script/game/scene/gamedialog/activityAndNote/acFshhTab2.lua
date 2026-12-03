-- 银龙部队 个人总伤害
acFshhTab2=commonDialog:new()

function acFshhTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acFshhTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self.rankData = {}

    self:initTableView()

    return self.bgLayer
end

-- 刷新排行数据
function acFshhTab2:refreshData()
    
end

function acFshhTab2:initTableView()
    -- tv
    self.lbXTb = {55, 320, 530}
    local tvY = 120
    local tvH = G_SH - tvY - 200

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

    -- 自己的排行数据
    self:refreshSelfRank()

    -- 排名奖励预览
    local function showRFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local rankCfg = acFshhVoApi:getAcCfg("rankList")
        local rTb = {}
        for k, v in pairs(rankCfg) do
            table.insert(rTb, {range=v.rank, r=v.r})
        end
        require("luascript/script/game/gamemodel/activity/acYlbdVoApi")
        local descStr = ""--getlocal("ac_ylbd_lb_rankNeed2", {acYlbdVoApi:getAcCfg("pRankBoss")})
        acYlbdVoApi:showRankRewardSD(self.layerNum+1, rTb, descStr)
    end
    local btnPreview = G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW-40, 40), nil, "adj_icon_rewardPreview.png", "adj_icon_rewardPreview.png", showRFunc, {anchorCcp=ccp(0.5, 0.5), childNum=5, touchNum=7})
end

function acFshhTab2:eventHandler(handler,fn,idx,cel)
    local cellH=115
    if fn=="numberOfCellsInTableView" then
        return #self.rankData
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(G_SW, cellH)
    elseif fn=="tableCellAtIndex" then

        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellIdx = idx + 1
        local cellData = self.rankData[cellIdx]
        
        -- 背景
        local bgStr = "ac_bbw_rank_bkg"..cellIdx..".png"
        if idx >= 3 then
            bgStr = "ac_bbw_rank_bkg4.png"
        end
        local cellBkg = G_addSp(cell, ccp(G_SW/2, cellH/2), bgStr, {anchorCcp=ccp(0.5, 0.5), childNum=1})
        
        local bgWidth = cellBkg:getContentSize().width
        local bgHeight = G_getH(cellBkg)

        -- 排名值
        local rankSpX = self.lbXTb[1]
        local rankSpY = bgHeight/2
        if cellIdx >= 1 and cellIdx <= 3 then
            local rankicon = "common_rank"..cellIdx.."Icon.png"
            local rankNumIcon = G_addSp(cell, ccp(rankSpX, cellBkg:getPositionY()), rankicon, {anchorCcp=ccp(0.5, 0.5), childNum=2})
        else
            local numBg = G_addSp(cell, ccp(rankSpX, cellBkg:getPositionY()), "common_rank4Icon.png", {anchorCcp=ccp(0.5, 0.5), childNum=2})
            G_addWrapLb(numBg, getCenterPoint(numBg), cellIdx, 20, 60, {anchorCcp=ccp(0.5, 0.5), lbType="center", lbTypeV="center"})
        end

        if cellData and next(cellData) then
            -- 头像
            local params = {}
            params.posX = 155
            params.posY = cellBkg:getPositionY()
            params.headWidth = 80
            params.parent = cell
            -- local picData = Split(tostring(cellData[5]), "-")
            params.pic = cellData[4] or 1
            params.border = cellData[5] or ""
            params.add = cellData[6] or ""
            G_addPhotoCommon(params, true)
            local str = "S" .. cellData[1]
            -- 玩家名字
            local serverLb = G_addWrapLb(cell, ccp(self.lbXTb[2], G_getH(cellBkg)/2 + 15), str, G_getLS(20, 18), 230, {anchorCcp=ccp(0.5, 0.5), lbType="center", childNum=2})

            local nameLb = G_addWrapLb(cell, ccp(self.lbXTb[2], G_getH(cellBkg)/2 - 15),  cellData[3], G_getLS(20, 18), 230, {anchorCcp=ccp(0.5, 0.5), lbType="center", childNum=2})
        
            -- 个人总伤害
            local valueLb = G_addLb(cell, ccp(self.lbXTb[3], G_getH(cellBkg)/2), getlocal("serverwar_reward_desc2", {FormatNumber(cellData[7])}), G_getLS(20,18), {anchorCcp=ccp(0.5, 0.5), childNum=2})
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

function acFshhTab2:updateUI(rankInfo)
    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == false then
        return
    end

    local vo = acFshhVoApi:getAcVo()
    if vo ~= nil then
        if activityVoApi:isStart(vo) == false then
            if self ~= nil then
                self:close()
            end
        elseif self ~= nil then
            if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
                if rankInfo and SizeOfTable(rankInfo) > 0 then
                    self.rankData = rankInfo
                    self.tv:reloadData()
                    self.noDataLb:setVisible(false)
                else
                    self.noDataLb:setVisible(true)
                end
                self:refreshSelfRank()
            end
        end
    end
end

-- 自己的总榜排行数据
function acFshhTab2:refreshSelfRank()
    local vo = acFshhVoApi:getAcVo()
    if self.rankSelfLayer then
        self.rankSelfLayer:removeFromParentAndCleanup(true)
        self.rankSelfLayer = nil
    end
    self.rankSelfLayer = CCLayer:create()
    self.rankSelfLayer:setAnchorPoint(ccp(0,0))
    self.rankSelfLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.rankSelfLayer, 4)

    -- local selfRankContainer = G_addScale9Sp(self.rankSelfLayer, ccp(0, 0), "new_build_bkg1.png", CCRect(110, 91, 1, 1), CCSizeMake(G_SW, 100), {anchorCcp=ccp(0, 0)})
    local selfRankContainer = LuaCCScale9Sprite:createWithSpriteFrameName("ac_ftyx_rank_floor.png", CCRect(300, 10, 10, 10),function()end)
    selfRankContainer:setAnchorPoint(ccp(0.5, 0.5))
    selfRankContainer:setPosition(G_SW / 2,53)
    selfRankContainer:setContentSize(CCSize(G_SW - 10, 105))
    self.rankSelfLayer:addChild(selfRankContainer)

    local vo = acFshhVoApi:getAcVo()
    local selfLbX = 60
    local scoreNum = vo.score or 0
    local rankNum = -1

    for k, v in pairs(self.rankData) do
        if G_checkIsSameNumber(v[2], playerVoApi:getUid()) == true then
            rankNum = k
            scoreNum = v[7]
            do break end
        end
    end

    local rankNums = acFshhVoApi:getAcCfg("rankLimit")
    local rankX = acFshhVoApi:getAcCfg("rankNums")
    local rankStr = getlocal("ac_fshh_rankDesc", {FormatNumber(rankNums)})
    local lbW = 490
    local lbSize = G_getLS(20, 18)
    -- 我的积分
    local scoreLb = G_addWrapLb(selfRankContainer, ccp(selfLbX, G_getH(selfRankContainer)-20), getlocal("ac_fshh_title", {FormatNumber(scoreNum)}), lbSize, lbW , {anchorCcp=ccp(0, 1), lbType="left", childNum=1})

    -- 我的排名
    if rankNum ~= -1 then
        rankStr = rankNum
    elseif rankNum == -1 and scoreNum >= rankNums then --ac_fshh_title
        rankStr = rankX .. "+"--getlocal("dimensionalWar_out_of_rank")
    end
    local rankLbStr = getlocal("ac_yjxd_rank_myrank", {rankStr})
    G_addWrapLb(selfRankContainer, ccp(selfLbX, scoreLb:getPositionY() - G_getH(scoreLb)-5), rankLbStr, lbSize, lbW , {anchorCcp=ccp(0, 1), lbType="left", childNum=1})
end

function acFshhTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
