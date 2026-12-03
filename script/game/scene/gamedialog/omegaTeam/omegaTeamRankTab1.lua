-- 排行奖励页签
omegaTeamRankTab1 = {}

function omegaTeamRankTab1:new(parentLayer)
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    self.parentLayer = parentLayer
    if parentLayer then
        self.layerNum = parentLayer.layerNum
    end

    return nc
end

function omegaTeamRankTab1:init()
    self.bgLayer = CCLayer:create()
    self:initSelfInfo()
    self:initUI()
    return self.bgLayer
end

-- 个人伤害数据
function omegaTeamRankTab1:initSelfInfo()
    -- 自己的排行数据
    local fontSize = G_getLS(20, 18)

    local bgHeight = 150
    local rewardBg = G_addScale9Sp(self.bgLayer, ccp(G_SW * 0.5, 5), "omg_selfInfo_bg.png", CCRect(14, 14, 1, 1), CCSizeMake(G_SW - 20, bgHeight), {anchorCcp=ccp(0.5, 0), childNum=1} )

    local canReward,rewardInfo,hadReawrd = omegaTeamVoApi:isHasLastWeekRankToGet()
    self.canReward = canReward
    local rewardBtn, rewardMenu
    local btnScale = 1

    local function getRewardHandl( )
        local function refreshBtn(reward)
            if rewardBtn then
                rewardBtn:setEnabled(false)
            end

            self.canReward = false

            local btnLb = tolua.cast(self.btnLb, "CCLabelTTF")
            if btnLb then
                btnLb:setString(getlocal("activity_hadReward"))
            end
        end
        omegaTeamVoApi:socketGetLastDayReward(refreshBtn)
    end
    
    -- 领奖按钮
    local btnStr = getlocal("daily_scene_get")
    if hadReawrd then
        btnStr = getlocal("activity_hadReward")
    end
    rewardBtn, rewardMenu = G_addBtn(rewardBg, self.layerNum, ccp(G_getW(rewardBg) - 60, bgHeight/2), btnStr, "newUI_btn3.png", "newUI_btn3.png", getRewardHandl, {anchorCcp=ccp(1, 0.5), touchNum=3, scale=btnScale, fsize=fontSize/btnScale, lbTag=11})

    local btnLb = tolua.cast(rewardBtn:getChildByTag(11),"CCLabelTTF")
    btnLb:setString(btnStr)
    self.btnLb = btnLb

    -- 更新奖励状态
    local rewardBid = omegaTeamVoApi:getRewardBid()
    local rewardFlag = 0

    if canReward == false and hadReawrd == nil then -- 未上榜
        local unEntryLb = G_addLb(rewardBg, ccp(50, G_getH(rewardBg)/2), getlocal("backstage30816"), fontSize, {anchorCcp=ccp(0, 0.5), childNum=1, fColor=G_ColorRed})
        rewardBtn:setEnabled(false)

        rewardFlag = 0
    elseif hadReawrd ~= nil then
        local rankIdx = rewardInfo[1] or getlocal("alliance_info_content")

        -- 我的排行
        local myRank = G_addLb(rewardBg, ccp(20,bgHeight * 0.75), getlocal("shanBattle_myRank", {""}), fontSize, {anchorCcp=ccp(0,0.5), childNum=1, fColor=G_subTitleColor})
        local myRankLb = G_addLb(rewardBg, ccp(myRank:getPositionX() + G_getW(myRank) + 2, myRank:getPositionY()), rewardInfo[1] or 0, fontSize, {anchorCcp=ccp(0,0.5), childNum=1})
        -- 我的奖励
        local myRewardLb = G_addLb(rewardBg, ccp(20,bgHeight * 0.5), getlocal("omegaTeam_lb16"), fontSize, {anchorCcp=ccp(0,0.5), childNum=1, fColor=G_subTitleColor})

        local rewardIdx = rewardInfo[3] or nil
        local rewardNameStr = rewardIdx and getlocal("ac_bbw_rank"..rewardIdx) or getlocal("alliance_info_content")
        local myRewardIdx = G_addLb(rewardBg, ccp(myRewardLb:getPositionX() + G_getW(myRewardLb) + 2, myRewardLb:getPositionY()), rewardNameStr, fontSize, {anchorCcp=ccp(0,0.5), childNum=1})

        -- 昨日总伤害
        local hurtNumLb = G_addLb(rewardBg, ccp(20, bgHeight * 0.25), getlocal("omegaTeam_lb18"), fontSize, {anchorCcp=ccp(0,0.5), childNum=1, fColor=G_subTitleColor})
        local hurtNum = rewardInfo[2] and FormatNumber(rewardInfo[2]) or 0
        local hurtValueLb = G_addLb(rewardBg, ccp(hurtNumLb:getPositionX() + G_getW(hurtNumLb) + 2, hurtNumLb:getPositionY()), hurtNum, fontSize, {anchorCcp=ccp(0,0.5), childNum=1})

        rewardBtn:setEnabled(not hadReawrd and true or false)


        if hadReawrd then
            rewardFlag = 0
        else
            rewardFlag = 1
        end
    end
    omegaTeamVoApi:setTip(rewardFlag, rewardBid)

    -- 剩余领奖时间
    self.omegaTeamLastTLb = G_addLb(self.bgLayer, ccp(G_SW * 0.5, rewardBg:getPositionY() + G_getH(rewardBg) + 10), "", fontSize, {fColor=G_ColorWhite, anchorCcp=ccp(0.5, 0), childNum=1})


    -- 小队坐标
    local ets = omegaTeamVoApi:getTeamEts()
    local teamPos = omegaTeamVoApi:getTeamPos()
    if ets and base.serverTime < ets and teamPos then
        local str = getlocal("search_base_report_desc_4", {teamPos.x, teamPos.y})
        local posLb = G_addLb(rewardBg, ccp(rewardMenu:getPositionX() - G_getW(rewardBtn)/2, rewardMenu:getPositionY() - G_getH(rewardBtn)/2 - 5), str, fontSize, {fColor=G_ColorWhite, anchorCcp=ccp(0.5, 1), childNum=1})
        local function gotoHandler()
            if mainUI:changeToWorld()==true then
                worldScene:focus(teamPos.x, teamPos.y)
            end
            if self.parentLayer then
                self.parentLayer:close()
            end
            G_closeAllCommonDialog()
        end
        local gotoBtn = G_addBtn(rewardBg, self.layerNum, ccp(posLb:getPositionX() + G_getW(posLb)/2 + 5, posLb:getPositionY() - G_getH(posLb)/2), "", "acDE_troopsDetail_arrowBtn.png", "acDE_troopsDetail_arrowBtn.png", gotoHandler, {touchNum=2, anchorCcp=ccp(0, 0.5), childNum=1})
    end

    self.rewardBg = rewardBg

end

function omegaTeamRankTab1:initUI()
    -- 领奖剩余时间
    local fontSize = G_getLS(20, 16)

    -- tableView
    local tvWidth,tvHeight = G_SW, G_SH - 160 - self.omegaTeamLastTLb:getPositionY() - G_getH(self.omegaTeamLastTLb)
    local cellHeight = 115

    local rankRewardNum = SizeOfTable(omegaTeamVoApi:getOmegaTeamCfg("Rank"))

    local function tvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return rankRewardNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(tvWidth, cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()
            
            local bgWidth,bgHeight = tvWidth - 20,cellHeight - 3
            local cellBkgStr = "acDE_cellBkg.png"

            local rankBg = G_addScale9Sp(cell, ccp(tvWidth * 0.5,cellHeight), cellBkgStr, CCRect(15, 15, 1, 1), CCSizeMake(bgWidth,bgHeight), {anchorCcp=ccp(0.5, 1), touchNum=1, layerNum=self.layerNum})

            local rankArea, rewardTb = omegaTeamVoApi:getLastDayAllRankInfoInCell(idx + 1)

            -- 奖励名字级对应排名
            local rewardNameStr = getlocal("ac_bbw_rank"..(idx + 1)).." : "
            if idx == 0 then
                rewardNameStr = rewardNameStr..getlocal("rankOne", {1})
            else
                rewardNameStr = rewardNameStr..(idx < (rankRewardNum - 1) and getlocal("rankTwo",{rankArea[1],rankArea[2]}) or getlocal("omegaTeam_lb20",{rankArea[1]}))
            end

            local rewardNameLb = G_addWrapLb(rankBg, ccp(30, G_getH(rankBg)/2), rewardNameStr, fontSize, 220, {anchorCcp=ccp(0, 0.5), childNum=1})

            -- 奖励
            for k,v in pairs(rewardTb) do
                local icon,scale = G_getItemIcon(v,70,true,self.layerNum)
                icon:setTouchPriority(-(self.layerNum-1)*20-3)
                rankBg:addChild(icon)
                icon:setAnchorPoint(ccp(0,0.5))
                icon:setPosition(280 + ( k - 1) * 80,G_getH(rankBg)/2)

                local numLb = GetTTFLabel("x" .. FormatNumber(v.num),20)
                numLb:setAnchorPoint(ccp(1,0))
                icon:addChild(numLb,4)
                numLb:setPosition(icon:getContentSize().width-5, 5)
                numLb:setScale(1/scale)
            end

            return cell
        end
    end
    local hd=LuaEventHandler:createHandler(tvCallBack)
    local tableView=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(tvWidth, tvHeight),nil)
    tableView:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    tableView:setPosition(ccp(0, self.omegaTeamLastTLb:getPositionY() + G_getH(self.omegaTeamLastTLb)))
    self.bgLayer:addChild(tableView,2)
    tableView:setMaxDisToBottomOrTop(200)

end

function omegaTeamRankTab1:tick()
    if self then
        local omegaTeamLastTLb = tolua.cast(self.omegaTeamLastTLb, "CCLabelTTF")
        if omegaTeamLastTLb then -- 奖励没领
            local str = ""
            if self.canReward == true then
                str = omegaTeamVoApi:getLastWeekRankAwardTime()
            end
            omegaTeamLastTLb:setString(str)
        end

        -- 到了下一个领奖周期
        local leftTime = omegaTeamVoApi:getRewardBeginTime() - base.serverTime -- 这个周期剩余的领奖时间
        if leftTime <= 0 then
            self:refreshData()
        end
    end
end

-- 刷新自己的排行数据
function omegaTeamRankTab1:refreshMyRank()
    local rewardBg = tolua.cast(self.rewardBg,"LuaCCScale9Sprite")
    if self.rewardBg and rewardBg then
        self.rewardBg:removeFromParentAndCleanup(true)
        self.rewardBg = nil

        self:initSelfInfo()
    end
end

-- 刷新数据
function omegaTeamRankTab1:refreshData()
    if omegaTeamVoApi:isCanEnter() == true then
        -- 现在是周几
        local weekDay = G_getFormatWeekDay(base.serverTime)
        local beginDay = omegaTeamVoApi:getOmegaTeamCfg("rewardTime")

        local function refreshUI()
            self:refreshMyRank()
        end                    
        local function reqEnd()
            -- 请求上周排行数据
            omegaTeamVoApi:socketGetLastWeekHurtRankData(refreshUI)
        end
        -- 先初始化 （排行奖励是否领取在这）
        omegaTeamVoApi:requestInit(reqEnd)
    end
end

function omegaTeamRankTab1:dispose()

    self.layerTb = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
	end
    self.rewardBg = nil
    self.canReward = nil
    self.btnLb = nil
    self.omegaTeamLastTLb = nil
    self.parentLayer = nil
    self = nil
end