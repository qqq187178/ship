-- 下水试航 页签三：排行榜
acXsshTab3=commonDialog:new()

function acXsshTab3:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end

function acXsshTab3:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self.chooseIdx = nil

    self.rankData = {}
    self.rankNum = -1
    
    self:initTableView()

    return self.bgLayer
end

function acXsshTab3:initTableView()
    -- 活动时间
    local sy=G_SH-185
    local fontSize = G_getLS(20, 18)
    local timeStr1 = ""

    local vo=acXsshVoApi:getAcVo()
	if vo then
		timeStr1=activityVoApi:getActivityTimeStr(vo.et-86400+60, vo.et)
	end

    local timeLabel1 = G_addLb(self.bgLayer, ccp(G_SW/2, sy), getlocal("recRewardTime"), fontSize, {anchorCcp=ccp(0.5, 0),childNum=12,fColor=G_subTitleColor})
    local timeLabel2 = G_addLb(self.bgLayer, ccp(G_SW/2, sy), timeStr1, fontSize, {anchorCcp=ccp(0.5, 1),childNum=12})
    
    -- i
    local rankCfg = acXsshVoApi:getAcCfg("ranking")
    local rankNeed = rankCfg[#rankCfg].need1
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW - 25, sy), 3, "ac_xssh_info", {childNum=12, anchorCcp=ccp(1, 0.5), paramTb={{}, {}, {rankNeed}}})

    local rankCfg = acXsshVoApi:getAcCfg("ranking")
    self.rankLimit = rankCfg[#rankCfg].range[2]


    self.lbXTb = {55, 320, 530}
    
    -- 排行榜标题
    local rankTitleBg = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, G_SH-260), "newUI_bkg9.png", CCRect(9,9,2,2), CCSizeMake(G_SW-20,30), {anchorCcp=ccp(0.5, 0), childNum=1})
    local titleY = rankTitleBg:getPositionY()+G_getH(rankTitleBg)/2
    local titleFontSize = G_getLS(20, 18)
    -- 排名
    G_addWrapLb(self.bgLayer, ccp(self.lbXTb[1], titleY), getlocal("alliance_scene_rank"), titleFontSize, 100 , {anchorCcp=ccp(0.5, 0.5), lbType="center", childNum=2})
    -- 军团
    G_addWrapLb(self.bgLayer, ccp(self.lbXTb[2], titleY), getlocal("heroTrial_help_title1"), titleFontSize, 200 , {anchorCcp=ccp(0.5, 0.5), lbType="center", childNum=2})
    -- 奖励
    G_addWrapLb(self.bgLayer, ccp(self.lbXTb[3], titleY), getlocal("ac_xssh_scoreDesc"), titleFontSize, 200, {anchorCcp=ccp(0.5, 0.5), lbType="center", childNum=2})

    -- tv
    local tvY = 120
    local tvH = rankTitleBg:getPositionY() - 5 - tvY

    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(tvCallBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW, tvH),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(0,tvY))
    self.bgLayer:addChild(self.tv,3)

    -- 自己的排行数据
    self:refreshSelfRank()

    -- 没有排行数据的提示
    self.noDataLb = G_addLb(self.bgLayer, ccp(G_SW/2, tvY+tvH/2), getlocal("platWar_noRecord"), G_getLS(20,18), {anchorCcp=ccp(0.5, 0.5)})
    self.noDataLb:setVisible(false)
    if SizeOfTable(self.rankData) <= 0 then
        self.noDataLb:setVisible(true)
    end

end

-- 自己的排行数据
function acXsshTab3:refreshSelfRank()
    if self.rankSelfLayer then
        self.rankSelfLayer:removeFromParentAndCleanup(true)
        self.rankSelfLayer = nil
    end
    self.rankSelfLayer = CCLayer:create()
    self.rankSelfLayer:setAnchorPoint(ccp(0,0))
    self.rankSelfLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.rankSelfLayer, 4)

    local selfRankBg = G_addSp(self.rankSelfLayer, ccp(G_SW/2, 5), "newUI_selfRankBg.png", {anchorCcp=ccp(0.5, 0), childNum=0})

    local vo = acXsshVoApi:getAcVo()
    local selfLbX = 20
    local scoreNum = acXsshVoApi:getAcScore()
    -- local rankNum = -1

    -- for k, v in pairs(self.rankData) do
    --     if G_checkIsSameNumber(v[1], playerVoApi:getUid()) == true then
    --         rankNum = k
    --         do break end
    --     end
    -- end

    local rankNum = self.rankNum

    local rankCfg = acXsshVoApi:getAcCfg("ranking")
    local rankNeed = rankCfg[#rankCfg].need1
    local rankStr = getlocal("ac_xssh_rankDesc", {FormatNumber(rankNeed)})
    local lbW = 375
    local lbSize = G_getLS(20, 18)
    -- 我的积分
    local scoreLb = G_addWrapLb(selfRankBg, ccp(selfLbX, G_getH(selfRankBg)-20), getlocal("ac_xssh_myScore", {G_countDigit(scoreNum)}), lbSize, lbW , {anchorCcp=ccp(0, 1), lbType="left", childNum=1, fColor=G_subTitleColor})

    -- 我的排名
    if rankNum ~= -1 then
        rankStr = rankNum
    elseif rankNum == -1 and scoreNum >= rankNeed then
        rankStr = getlocal("dimensionalWar_out_of_rank")
    end
    local rankLbStr = getlocal("ac_yjxd_rank_myrank", {rankStr})
    G_addWrapLb(selfRankBg, ccp(selfLbX, scoreLb:getPositionY() - G_getH(scoreLb)-5), rankLbStr, lbSize, lbW, {anchorCcp=ccp(0, 1), lbType="left", childNum=1})
    
    local btnY = G_getH(selfRankBg)/2

    local function btnHandler(tag, obj)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if tag == 1 then -- 领奖
            local function getRCallBack()
                self:refreshBtn()
            end
            acXsshVoApi:getRankReward(getRCallBack)
        else -- 奖励预览
            local rankCfg = acXsshVoApi:getAcCfg("ranking")
            -- local rTb = {}
            -- for k, v in pairs(rankCfg) do
            --     table.insert(rTb, {range=v.range, r=v.r})
            -- end
    
            -- require "luascript/script/game/scene/gamedialog/activityAndNote/acJjjgRankRewardSD"
            -- local td = acJjjgRankRewardSD:new(rTb)
            -- local params = {layerNum = self.layerNum+1, titleStr = getlocal("arena_rankReward"), width = 540, height = 670, noTouch=true, botDesc=descStr}
            -- td:init(params)

            -- 奖励数据
            local rTb = {}
            for k, v in pairs(rankCfg) do
                local temData = {rank=v.range, r=v.r}
                table.insert(rTb, temData)
            end
            require "luascript/script/game/scene/gamedialog/activityAndNote/acFtyxRankRewardDialog"
            local td = acFtyxRankRewardDialog:new()
            local initData = {
                layerNum = self.layerNum+1,
                titleStr = getlocal("arena_rankReward"),
                noTouch = true,
                type = "xssh",
                rankList = rTb,
            }
            td:init(initData)
        end
    end
    local vo = acXsshVoApi:getAcVo()
    -- 领奖按钮
    local btnStr = getlocal("newGiftsReward")
    if vo.rw == 1 then
        btnStr = getlocal("activity_hadReward")
    end

    local btnR = G_addBtn(selfRankBg, self.layerNum, ccp(G_getW(selfRankBg)-168, btnY), btnStr, "newUI_btn6.png", "newUI_btn6.png", btnHandler, {anchorCcp=ccp(0.5, 0.5), childNum=5, touchNum=7, tag=1})
    if rankNum == -1 or (vo.rw == 1) or (acXsshVoApi:isRewardTime() == false) then
        btnR:setEnabled(false)
    end
    -- 排名奖励预览
    local btnPreview = G_addBtn(selfRankBg, self.layerNum, ccp(G_getW(selfRankBg)-50, btnY), "", "adj_icon_rewardPreview.png", "adj_icon_rewardPreview.png", btnHandler, {anchorCcp=ccp(0.5, 0.5), childNum=5, touchNum=7, tag=2})

end

function acXsshTab3:eventHandler(handler,fn,idx,cel)
    local cellH=115
    if fn=="numberOfCellsInTableView" then
        -- return  math.max(self.rankLimit, #self.rankData)
        return  #self.rankData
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


        if cellData and type(cellData) == "table" and next(cellData) then
            -- 头像
            local params = {}
            params.posX = 155
            params.posY = cellBkg:getPositionY()
            params.headWidth = 80
            params.parent = cell

            params.pic = cellData[4] or 1
            params.border = cellData[5] or ""
            params.add = cellData[6] or ""
            
            G_addPhotoCommon(params, true)

            -- 玩家名字、区服
            local nameStr =  "【"..GetServerNameByID(cellData[1]).."】\n"..cellData[3]
            -- local nameStr = cellData[3]
            local nameLb = G_addWrapLb(cell, ccp(self.lbXTb[2], G_getH(cellBkg)/2), nameStr, G_getLS(20, 18), 230, {anchorCcp=ccp(0.5, 0.5), lbType="center", childNum=2, fColor=G_subTitleColor})
        
            -- 积分值
            local valueLb = G_addLb(cell, ccp(self.lbXTb[3], G_getH(cellBkg)/2), FormatNumber(cellData[7]), G_getLS(20,18), {anchorCcp=ccp(0.5, 0.5), childNum=2})
        else
            local needScore = 0
            local rankCfg = acXsshVoApi:getAcCfg("ranking")
            for k, v in pairs(rankCfg) do
                if (idx+1) >= v.range[1] and (idx+1) <= v.range[2] then
                    needScore = v.need1
                end
            end

            G_addWrapLb(cell, ccp(self.lbXTb[2], G_getH(cellBkg)/2), getlocal("ac_xssh_rankDesc",{needScore}), 20, 490, {anchorCcp=ccp(0.5, 0.5), lbType="center", lbTypeV="center"})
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

function acXsshTab3:refreshBtn()
    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == true then
        -- 刷新领奖按钮状态
        self:refreshSelfRank()
    end
end

function acXsshTab3:updateUI(rankInfo)
    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == false then
        return
    end
    if rankInfo then
        if rankInfo[2] then
            self.rankNum = rankInfo[2]
        end
        if rankInfo[1] then
            self.rankData = rankInfo[1]
        end
    end

    local vo = acXsshVoApi:getAcVo()
    if vo ~= nil then
        if activityVoApi:isStart(vo) == false then
        elseif self ~= nil then
            if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
                if self.rankData and SizeOfTable(self.rankData) > 0 then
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

function acXsshTab3:dispose()
    self.layerNum = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end