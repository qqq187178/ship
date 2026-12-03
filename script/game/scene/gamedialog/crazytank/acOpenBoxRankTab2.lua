-- 集结进攻 总榜
acOpenBoxRankTab2={}

function acOpenBoxRankTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acOpenBoxRankTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self.rankData = {}

    self:initTableView()

    return self.bgLayer
end

-- 刷新排行数据
function acOpenBoxRankTab2:refreshData()
    
end

function acOpenBoxRankTab2:initTableView()
    -- tv
    self.vo = crazytankVoApi:getVo()
    self.rankData = self.vo.list[2]

    self.lbXTb = {55, 320, 530}
    local tvY = 100
    local tvH = G_SH - tvY - 385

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

    -- 标题
    local titleY = G_SH-373
    local titleFontSize = G_getLS(20, 18)
    G_addWrapLb(self.bgLayer, ccp(self.lbXTb[1], titleY), getlocal("alliance_scene_rank"), titleFontSize, 100 , {anchorCcp=ccp(0.5, 0.5), lbType="center", childNum=4})
    G_addWrapLb(self.bgLayer, ccp(self.lbXTb[2], titleY), getlocal("heroTrial_help_title1"), titleFontSize, 200 , {anchorCcp=ccp(0.5, 0.5), lbType="center", childNum=4})
    G_addWrapLb(self.bgLayer, ccp(self.lbXTb[3], titleY), getlocal("ac_kxz_rank_title3_2"), titleFontSize, 200, {anchorCcp=ccp(0.5, 0.5), lbType="center", childNum=4})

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
        --PlayEffect(audioCfg.mouseClick)

        require "luascript/script/game/gamemodel/activity/acJjjgVoApi"
        local rankCfg = crazytankVoApi:getActivityCfg().finalRank
        local rTb = {}
        for k, v in pairs(rankCfg) do
            table.insert(rTb, {range=v.rank, r=v.r})
        end
        acJjjgVoApi:showRankRewardSD(self.layerNum+1, rTb)
    end
    local btnPreview = G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW-40, 40), nil, "adj_icon_rewardPreview.png", "adj_icon_rewardPreview.png", showRFunc, {anchorCcp=ccp(0.5, 0.5), childNum=5, touchNum=7})
end

function acOpenBoxRankTab2:eventHandler(handler,fn,idx,cel)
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
            params.posX = 160
            params.posY = cellBkg:getPositionY()+40
            params.headWidth = 80
            params.parent = cell
            params.pic = cellData[4]
            params.border = cellData[5]
            params.add = cellData[6]
            G_addPhotoCommon(params)
    
            -- 玩家名字
            local nameLb = G_addWrapLb(cell, ccp(self.lbXTb[2], G_getH(cellBkg)/2), cellData[3], G_getLS(20, 18), 230, {anchorCcp=ccp(0.5, 0.5), lbType="center", childNum=2})
        
            -- 积分
            local valueLb = G_addLb(cell, ccp(self.lbXTb[3], G_getH(cellBkg)/2), G_countDigit(cellData[7]), G_getLS(20,18), {anchorCcp=ccp(0.5, 0.5), childNum=2})
        else
            -- 需要积分达到多少
            -- local rankCfg = acJjjgVoApi:getAcCfg("rankList")[2]
            local needScore = crazytankVoApi:getActivityCfg().finalRankLimit or 0
            -- for k, v in pairs(rankCfg) do
            --     if cellIdx >= v.range[1] and cellIdx <= v.range[2] then
            --         needScore = v.need1
            --         do break end
            --     end
            -- end

            G_addWrapLb(cellBkg, getCenterPoint(cellBkg), getlocal("ac_jjjg_rankNeed", {needScore}), G_getLS(20, 18), 400, {anchorCcp=ccp(0.5, 0.5), lbType="center", childNum=2})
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

function acOpenBoxRankTab2:updateUI(rankInfo)
    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == false then
        return
    end

    local vo = crazytankVoApi:getVo()
    if vo ~= nil then
        if activityVoApi:isStart(vo) == false then
            if self ~= nil then
                self:close()
            end
        elseif self ~= nil then
            if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
                if  self.rankData and  SizeOfTable( self.rankData) > 0 then
                    -- self.rankData = {
                    --     {1, 1, "aaa", 55, "", "", 11, 129000000},
                    --     {1, 1, "bbb", 55, "", "", 12, 129000000},
                    --     {1, 1, "ccc", 55, "", "", 20, 129000000},
                    -- }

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
function acOpenBoxRankTab2:refreshSelfRank()
    if self.rankSelfLayer then
        self.rankSelfLayer:removeFromParentAndCleanup(true)
        self.rankSelfLayer = nil
    end
    self.rankSelfLayer = CCLayer:create()
    self.rankSelfLayer:setAnchorPoint(ccp(0,0))
    self.rankSelfLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.rankSelfLayer, 4)

    local selfRankContainer = G_addScale9Sp(self.rankSelfLayer, ccp(0, 0), "new_build_bkg1.png", CCRect(110, 91, 1, 1), CCSizeMake(G_SW, 100), {anchorCcp=ccp(0, 0)})

    local vo = crazytankVoApi:getVo()
    self.vo = vo
    local selfLbX = 60
    local stageNum = 0
    local scoreNum = vo and vo.adventure[1] - 1 or 1
    local rankNum = vo and vo.rank[2] or -1
    local rankRCfg = crazytankVoApi:getActivityCfg().finalRank
    local limit = crazytankVoApi:getActivityCfg().finalRankLimit
    local color = G_ColorWhite
    local rankStr = getlocal("ac_kxz_rank_title3_2") .. getlocal("ac_kxz_rank_tips3", {limit})
    local lbW = 490
    local lbSize = G_getLS(20, 18)
    -- 我的积分
    local scoreLb = G_addWrapLb(selfRankContainer, ccp(selfLbX, G_getH(selfRankContainer)-20), getlocal("ac_kxz_rank_tips2", {G_countDigit(scoreNum)}), lbSize, lbW , {anchorCcp=ccp(0, 1), lbType="left", childNum=1})

    -- 我的排名
    if rankNum ~= -1 then
        color = G_ColorWhite
        rankStr = rankNum
    elseif rankNum == -1 and scoreNum >= limit then
        color = G_ColorWhite
        rankStr = getlocal("dimensionalWar_out_of_rank")
    end
    local rankLbStr = getlocal("ac_yjxd_rank_myrank", {rankStr})
    G_addWrapLb(selfRankContainer, ccp(selfLbX, scoreLb:getPositionY() - G_getH(scoreLb)-5), rankLbStr, lbSize, lbW , {fColor = color,anchorCcp=ccp(0, 1), lbType="left", childNum=1})
end

function acOpenBoxRankTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
