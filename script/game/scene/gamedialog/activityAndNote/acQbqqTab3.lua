acQbqqTab3=commonDialog:new()

function acQbqqTab3:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self
    return nc
end 

function acQbqqTab3:init(layerNum,parent)
    G_ap("public/acFtyx/acFtyx1")            --自己排名底图
    G_ap("public/acBbw/acBbwImages2021")
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self.rankData = {}
    self.serverRankData = {}
    self:initTableView()
    return self.bgLayer
end

-- 刷新排行数据
function acQbqqTab3:refreshData()
    
end

function acQbqqTab3:initTableView()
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
        require "luascript/script/game/scene/gamedialog/activityAndNote/acQbqqRankRewardSD"
        local td = acQbqqRankRewardSD:new()
        local rankList = acQbqqVoApi:getAcCfg("rankList")
        local params = {rankList = rankList,layerNum = self.layerNum + 1, titleStr = getlocal("ac_zbjlds_rewardDisplay"), width = 538, height = 720}
        td:init(params)
    end
    local btnPreview = G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW-31, 54), nil, "adj_icon_rewardPreview.png", "adj_icon_rewardPreview.png", showRFunc, {anchorCcp=ccp(1, 0.5), childNum=5, touchNum=7})
end

function acQbqqTab3:eventHandler(handler,fn,idx,cel)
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
        -- isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        -- isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end

function acQbqqTab3:updateUI(rankInfo)
    
    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == false then
        return
    end

    local vo = acQbqqVoApi:getAcVo()
    if vo ~= nil then
        if activityVoApi:isStart(vo) == false then
            if self ~= nil then
                self:close()
            end
        elseif self ~= nil then
            if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
                if rankInfo and SizeOfTable(rankInfo) > 0 then
                    -- self.rankData = rankInfo
                    self.serverRankData = {}
                    self.serverRankData = rankInfo
                    local rankNums = acQbqqVoApi:getAcCfg("rankNums")
                    self.rankData = {}
                    for i=1,math.min(rankNums, SizeOfTable(rankInfo)) do
                        self.rankData[i] = rankInfo[i]
                    end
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
function acQbqqTab3:refreshSelfRank()
    local vo = acQbqqVoApi:getAcVo()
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

    local vo = acQbqqVoApi:getAcVo()
    local selfLbX = 10
    local scoreNum = vo.p or 0
    local rankNum = -1

    for k, v in pairs(self.serverRankData) do
        if G_checkIsSameNumber(v[2], playerVoApi:getUid()) == true then
            rankNum = k
            scoreNum = v[7]
            do break end
        end
    end

    local rankNums = acQbqqVoApi:getAcCfg("rankLimit")
    local rankX = acQbqqVoApi:getAcCfg("rankNums") or 50
    local rankStr = getlocal("ac_fshh_rankDesc", {FormatNumber(rankNums)})
    local lbW = 350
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

    local btnItem
    local function clickBtnHandler(tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local function getRCallBack()
            if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
                self:refreshSelfRank()
                if self.parent and self.parent.refreshRedPoint then
                    self.parent:refreshRedPoint()
                end
                G_dadian2("ac_qbqq_rank_reward", 1)
            end
        end
        acQbqqVoApi:getRankReward(getRCallBack)
    end
   
    local bstr = vo.rank and  getlocal("activity_hadReward") or getlocal("newGiftsReward")

    if acQbqqVoApi:isRewardTime() == false then
        bstr = getlocal("ac_zcrw_btnStr1")
    end

    btnItem = G_addBtn(self.rankSelfLayer, self.layerNum, ccp(G_SW-104,28), bstr, "newUI_btn6.png","newUI_btn6.png", clickBtnHandler, {useBtn6=true, tag=11, anchorCcp=ccp(1,0), touchNum=6})

    if rankNum == -1 or (vo.rank) or (acQbqqVoApi:isRewardTime() == false) then
        btnItem:setEnabled(false)
    else
        btnItem:setEnabled(true)
    end
end

function acQbqqTab3:dispose()
    G_rp("public/acFtyx/acFtyx1")            --自己排名底图
    G_rp("public/acBbw/acBbwImages2021")
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
