acDdpTab2={}

function acDdpTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self
    self.curIndex = 1
    self.switchArr= {}
    return nc
end 

function acDdpTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self.rankData = {}

    self:initTableView()

    return self.bgLayer
end

-- 刷新排行数据
function acDdpTab2:refreshData()
    
end

function acDdpTab2:initTableView()
    -- tv
    self.lbXTb = {55, 320, 530}

    local titleArr = {
        {x = 30, title = getlocal("rank"),an = ccp(0,0.5),lbType="left"},
        {x = G_SW / 2, title = getlocal("heroTrial_help_title1"),an = ccp(0.5,0.5),lbType="center"},
        {x = G_SW - 110, title = getlocal("serverwar_point"),an = ccp(1,0.5),lbType="right"},
    }
    local tbg = G_addScale9Sp(self.bgLayer, ccp(G_SW/2,G_SH - 288), "newUI_bkg20.png", CCRect(9,9,2,2), CCSizeMake(G_SW-20, 30), {anchorCcp=ccp(0.5,0),tag=101})
    for index, value in ipairs(titleArr) do
        local cfg = titleArr[index]
        G_addWrapLb(tbg,ccp(cfg.x,15),cfg.title,20,200, {anchorCcp=cfg.an, lbType=cfg.lbType, childNum=1})
    end

    local tvH = G_SH - (G_SH - G_getPy(tbg)) - 8 - 107
    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(tvCallBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW, tvH),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(0,107))
    self.bgLayer:addChild(self.tv,3)

    -- 没有排行数据的提示
    self.noDataLb = G_addLb(self.bgLayer, ccp(G_SW/2,G_SH / 2), getlocal("platWar_noRecord"), G_getLS(20,18), {anchorCcp=ccp(0.5, 0.5)})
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

        local rankCfg = acDdpVoApi:getAcCfg("ranking")[self.curIndex]
        local rTb = {}
        for k, v in pairs(rankCfg) do
            table.insert(rTb, {range=v.range, r=v.r})
        end
        require("luascript/script/game/gamemodel/activity/acYlbdVoApi")
        local descStr = ""--getlocal("ac_ylbd_lb_rankNeed2", {acYlbdVoApi:getAcCfg("pRankBoss")})
        acYlbdVoApi:showRankRewardSD(self.layerNum+1, rTb, descStr)
    end
    local btnPreview = G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW-40, 40), nil, "adj_icon_rewardPreview.png", "adj_icon_rewardPreview.png", showRFunc, {anchorCcp=ccp(0.5, 0.5), childNum=5, touchNum=7})

    local getFucn = function()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        local function getRew()
            self:updateUI()
        end
        acDdpVoApi:getRankReward(self.curIndex, getRew)
    end
    --领取奖励
    local getRewardBtn,aa,getRewardlabel = G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW - 165, 40), getlocal("activity_continueRecharge_reward"), "newUI_btn4.png", "newUI_btn4.png", getFucn, {scale = 0.9,anchorCcp=ccp(0.5, 0.5), tag=2, childNum=5})
    self.getRewardBtn = getRewardBtn
    self.getRewardlabel = getRewardlabel
    self.getRewardBtn:setSelectedImage(nil)

    self:initSwitchTab()
    self:setSwitchTab(self.curIndex)
end

function acDdpTab2:eventHandler(handler,fn,idx,cel)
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
            local valueLb = G_addLb(cell, ccp(self.lbXTb[3], G_getH(cellBkg)/2), cellData[7], G_getLS(20,18), {anchorCcp=ccp(0.5, 0.5), childNum=2})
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

function acDdpTab2:updateUI(rankInfo)
    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == false then
        return
    end
    if rankInfo then
        self.rankInfo = rankInfo
    end
    local vo = acDdpVoApi:getAcVo()
    if vo ~= nil then
        if activityVoApi:isStart(vo) == false then
            if self ~= nil then
                self:close()
            end
        elseif self ~= nil then
            if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
                if self.rankInfo and SizeOfTable(self.rankInfo) > 0 then
                    self.rankData = self.rankInfo[1][self.curIndex]
                    self.tv:reloadData()
                end
                if self.rankData and SizeOfTable(self.rankData) > 0 then
                    self.noDataLb:setVisible(false)
                else
                    self.noDataLb:setVisible(true)
                end
                self:refreshSelfRank()
            end
        end
    end
    local state= acDdpVoApi:getRankRewardState(self.curIndex)
    self.getRewardBtn:setEnabled(state == 2)
    local rank = self.rankInfo[2]
    if rank and rank[self.curIndex] == -1 then
        self.getRewardBtn:setEnabled(false)
    end
    local textArr = {getlocal("ac_ddp_reward_title1"), getlocal("superEquipLimit_tab1_drawBtn"), getlocal("activity_jinjiezhuangbei_2")}
    self.getRewardlabel:setString(textArr[state])
end

-- 自己的总榜排行数据
function acDdpTab2:refreshSelfRank()
    local vo = acDdpVoApi:getAcVo()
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

    local vo = acDdpVoApi:getAcVo()
    local selfLbX = 60
    local scoreNum = self.curIndex == 1 and vo.cp or vo.mp
    local rankNum = -1

    for k, v in pairs(self.rankData) do
        if G_checkIsSameNumber(v[2], playerVoApi:getUid()) == true then
            rankNum = k
            scoreNum = v[7]
            do break end
        end
    end

    local rankX,rankNums = acDdpVoApi:getRankLimit(self.curIndex)
    local rankStr = getlocal("ac_fshh_rankDesc", {FormatNumber(rankNums)})
    local lbW = 490
    local lbSize = G_getLS(20, 18)
    -- 我的积分
    local slb = self.curIndex == 1 and "ac_fshh_title" or "ac_ddp_rank_title"
    local scoreLb = G_addWrapLb(selfRankContainer, ccp(selfLbX, G_getH(selfRankContainer)-20), getlocal(slb, {scoreNum}), lbSize, lbW , {anchorCcp=ccp(0, 1), lbType="left", childNum=1})

    -- 我的排名
    if rankNum ~= -1 then
        rankStr = rankNum
    elseif rankNum == -1 and scoreNum >= rankNums then --ac_fshh_title
        rankStr = rankX .. "+"--getlocal("dimensionalWar_out_of_rank")
    end
    local rankLbStr = getlocal("ac_yjxd_rank_myrank", {rankStr})
    G_addWrapLb(selfRankContainer, ccp(selfLbX, scoreLb:getPositionY() - G_getH(scoreLb)-5), rankLbStr, lbSize, lbW , {anchorCcp=ccp(0, 1), lbType="left", childNum=1})
end

function acDdpTab2:initSwitchTab()
    local x = 0
    local function switchFunc(t1,t2,tag)
        if self.curIndex == tag then
            return
        end
        self:setSwitchTab(tag)
        self.curIndex = tag
        self:updateUI()
    end
    local sfl = G_addSp(self.bgLayer, ccp(G_SW - 10,G_SH - 253),"ac_ddp_switch_bg.png", {anchorCcp=ccp(1,0), childNum=1})
    for i = 1, 2 do
        local sp = G_addSp(sfl, ccp(x,0),"ac_ddp_switch_btn1.png", {tag = i,callFun = switchFunc,layerNum = self.layerNum, anchorCcp=ccp(0,0), childNum=1})
        local lb = G_addWrapLb(sp, getCenterPoint(sp),getlocal("ac_ddp_rank_tab"..i),18,100, {anchorCcp=ccp(0.5,0.5), lbType="center", childNum=1})
        x = x + G_getW(sp) + 2
        self.switchArr[i] = {sp = sp}
    end
end

function acDdpTab2:setSwitchTab(tag)
    for key, value in pairs(self.switchArr) do
        local str = tag == key and "ac_ddp_switch_btn2.png" or "ac_ddp_switch_btn1.png"
        G_changeSprite(value.sp, str)
    end
end

function acDdpTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
