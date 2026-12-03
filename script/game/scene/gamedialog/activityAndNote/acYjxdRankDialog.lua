-- --营救行动 排行榜界面（已用）
acYjxdRankDialog = commonDialog:new()

function acYjxdRankDialog:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil 
    self.bgLayer1 = nil
    self.bgLayer2 = nil
    self.bgLayer3 = nil
    self.bgLayer4 = nil
    self.allTabs = {}
    return nc
end 

function acYjxdRankDialog:initTableView()
    self:initTitle()
   
end

function acYjxdRankDialog:setData(ranklist)
    self.allrankList = G_clone(ranklist)
end


function acYjxdRankDialog:initTitle()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    local vo = acYjxdVoApi:getAcVo()
    local cfg = vo.acCfg

    self.tableIndex = acYjxdVoApi:getNowThemId()

    if self.tableIndex > 4 then
		self.tableIndex = 4
	end
    self.showTroopsIndex1 = -1
    self.showTroopsIndex2 = -1
    self.showTroopsIndex3 = -1
    self.showTroopsIndex4 = -1
    self:addTabBtn()

    self.bgLayer1 = CCLayer:create()
    self.bgLayer2 = CCLayer:create()
    self.bgLayer3 = CCLayer:create()
    self.bgLayer4 = CCLayer:create()
    self.bgLayer:addChild(self.bgLayer1)
    self.bgLayer:addChild(self.bgLayer2)
    self.bgLayer:addChild(self.bgLayer3)
    self.bgLayer:addChild(self.bgLayer4)
    -- self.bgLayer1:setVisible(true) 
    -- self.bgLayer2:setVisible(false)
    -- self.bgLayer3:setVisible(false) 
    self.addStand1 = false 
    self.addStand2 = false
    self.addStand3 = false
    self.addStand4 = false

    local timeStr = activityVoApi:getActivityTimeStr(vo.st + 86400 * (self.tableIndex -1) *2 ,vo.st + 86400 * self.tableIndex *2)
    local endTimeBg = G_addSp(self.bgLayer, ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight - 175), "ac_yjxd_time_bg.png", {anchorCcp=ccp(0.5,0.5)})
    --榜单结束时间
    local endstr = getlocal("ac_rank_end_time",{timeStr})
    self.titleEnd = G_addWrapLb(endTimeBg, ccp(endTimeBg:getContentSize().width /2, endTimeBg:getContentSize().height /2), getlocal(endstr), G_getLS(22, 18), endTimeBg:getContentSize().width - 100, {anchorCcp=ccp(0.5, 0.5), lbType="center"})


     --奖励预览界面
    local function lookCallback()
        require "luascript/script/game/scene/gamedialog/activityAndNote/acYjxdRewardSmallDialog"
        local sDialog = acYjxdRewardSmallDialog:new()
		sDialog:init(self.layerNum + 1, self.tableIndex)
    end
    G_addBtn(endTimeBg, self.layerNum, ccp(G_VisibleSizeWidth - 70, 35), "", "ac_yjxd_btn_gift_rank.png", "ac_yjxd_btn_gift_rank.png", lookCallback, {anchorCcp=ccp(0.5,0.5), childNum=2, touchNum = 2})

    G_addInfoBtn(endTimeBg, self.layerNum, ccp(G_VisibleSizeWidth - 110, 35), 5, "ac_yjxd_rank_info", {childNum=2, anchorCcp=ccp(1, 0.5), paramTb={{},{},{cfg.rankScore},{},{}}})

    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    if self.tableIndex == 1 then
        local hd = LuaEventHandler:createHandler(tvCallBack)
        self.tv1 = LuaCCTableView:createWithEventHandler(hd,CCSizeMake(640, G_VisibleSizeHeight - 380),nil)
        self.tv1:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
        self.tv1:setPosition(ccp(0,155))
        self.bgLayer1:addChild(self.tv1,2)
    elseif self.tableIndex == 2 then
        local hd = LuaEventHandler:createHandler(tvCallBack)
        self.tv2 = LuaCCTableView:createWithEventHandler(hd,CCSizeMake(640, G_VisibleSizeHeight - 380),nil)
        self.tv2:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
        self.tv2:setPosition(ccp(0,155))
        self.bgLayer2:addChild(self.tv2,2)
    elseif self.tableIndex == 3 then
        local hd = LuaEventHandler:createHandler(tvCallBack)
        self.tv3 = LuaCCTableView:createWithEventHandler(hd,CCSizeMake(640, G_VisibleSizeHeight - 380),nil)
        self.tv3:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
        self.tv3:setPosition(ccp(0,155))
        self.bgLayer3:addChild(self.tv3,2)
    elseif self.tableIndex == 4 then
        local hd = LuaEventHandler:createHandler(tvCallBack)
        self.tv4 = LuaCCTableView:createWithEventHandler(hd,CCSizeMake(640, G_VisibleSizeHeight - 380),nil)
        self.tv4:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
        self.tv4:setPosition(ccp(0,155))
        self.bgLayer4:addChild(self.tv4,2)
    end

    --底部开始
    local downNode = LuaCCScale9Sprite:createWithSpriteFrameName("ac_yjxd_rankbotom_bg.png", CCRect(109, 182, 2, 1),function()end)
    downNode:setPosition(ccp(G_VisibleSizeWidth/2, downNode:getContentSize().height / 2))
    downNode:setContentSize(CCSize(640, 120))
    self.bgLayer:addChild(downNode)


    -- 底部文本
    local score = 0
    if self.allrankList[self.tableIndex][2].value ~= nil then
        if self.allrankList[self.tableIndex][2].value == 0 and vo.themeId >= self.tableIndex then
            if vo.themeScore["t"..self.tableIndex] == nil then
                score = 0
            else
                score =  vo.themeScore["t"..self.tableIndex][1]
            end
        else
            score = self.allrankList[self.tableIndex][2].value
        end
    end

    if self.allrankList[self.tableIndex][2].value == nil and vo.themeId >= self.tableIndex then
        if vo.themeScore["t"..self.tableIndex] == nil then
            score = 0
        else
            score =  vo.themeScore["t"..self.tableIndex][1]
        end
    end

    local rank = 0
    if self.allrankList[self.tableIndex][2].value ~= nil then
        rank = self.allrankList[self.tableIndex][2].myrank
    end

    self.myScore = G_addWrapLb(downNode, ccp(30, 30), getlocal("ac_yjxd_rank_myscore",{score}), G_getLS(22, 18), downNode:getContentSize().width - 300, {anchorCcp=ccp(0, 1), lbType="left"})
    self.myRank = G_addWrapLb(downNode, ccp(30, 60), getlocal("ac_yjxd_rank_myrank",{rank}), G_getLS(22, 18), downNode:getContentSize().width - 300, {anchorCcp=ccp(0, 1), lbType="left"})

    local time = vo.st + self.tableIndex * 2 * 86400 - base.serverTime
    self.lasttimeLb = G_addWrapLb(downNode, ccp(30, 90), getlocal("ac_yjxd_rank_myendtime",{GetTimeStrWithMinUnit(time)}), G_getLS(22,18), downNode:getContentSize().width - 300,{anchorCcp=ccp(0,1)})

    --领奖按钮
    local function takeCallback()
        local function realSwitchSubTab(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.yjxd then
                acYjxdVoApi:updateData(sData.data.yjxd)
                FormatItem2(sData.data.yjxd.rewards, true, true)
                self:setBtnState()
            end
        end
        socketHelper:yjxd_ranklistReward(realSwitchSubTab, self.tableIndex)
    end
    self.takeRewardbtn = G_addBtn(downNode, self.layerNum, ccp(G_VisibleSizeWidth - 70, 40), "", "ac_yjxd_rank_rewardIcon.png", "ac_yjxd_rank_rewardIcon.png", takeCallback, {anchorCcp=ccp(0.5,0.5), childNum=2, touchNum = 2})
    self:setBtnState()

end

function acYjxdRankDialog:eventHandler(handler,fn,idx,cel)
    local vo = acYjxdVoApi:getAcVo()
    local cfg = vo.acCfg
    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(self.allrankList[self.tableIndex][1])
    elseif fn=="tableCellSizeForIndex" then
        local height = 95
        if self.tableIndex == 1 then
            if idx == self.showTroopsIndex1 then
                height = 250
            end
        elseif self.tableIndex == 2 then
            if idx == self.showTroopsIndex2 then
                height = 250
            end
        elseif self.tableIndex == 3 then
            if idx == self.showTroopsIndex3 then
                height = 250
            end
        elseif self.tableIndex == 4 then
            if idx == self.showTroopsIndex4 then
                height = 250
            end
        end
        return  CCSizeMake(640,height)
    elseif fn=="tableCellAtIndex" then

        local cell=CCTableViewCell:new()
        cell:autorelease()
         -- 任务名下面的背景
        local bgstr = "ac_yjxd_rank_"..(idx+1)..".png"
        if idx >= 3 then
            bgstr = "ac_yjxd_rank_4.png"
        end
        local bkg
        if idx < 3 then 
            bkg = LuaCCScale9Sprite:createWithSpriteFrameName(bgstr, CCRect(400, 44, 2, 1),function()end)
        else 
            bkg = LuaCCScale9Sprite:createWithSpriteFrameName(bgstr, CCRect(14, 14, 1, 1),function()end)
        end
        local height = 47
        if self.tableIndex == 1 then
            if idx == self.showTroopsIndex1 then
                height = 200
            end
        elseif self.tableIndex == 2 then
            if idx == self.showTroopsIndex2 then
                height = 200
            end
        elseif self.tableIndex == 3 then
            if idx == self.showTroopsIndex3 then
                height = 200
            end
        elseif self.tableIndex == 4 then
            if idx == self.showTroopsIndex4 then
                height = 200
            end
        end
        bkg:setPosition(ccp(G_VisibleSizeWidth/2, height))
        bkg:setContentSize(CCSize(630, 90))
        cell:addChild(bkg)
        if idx == 0 or idx == 1 or idx ==2 then
            local rank = idx +1
            local rankicon = "ac_yjxd_rank_icon"..rank..".png"
            G_addSp(bkg, ccp(20, 45), rankicon, {anchorCcp=ccp(0, 0.5)})
        else
            local ranksmall = G_addSp(bkg, ccp(35, 45), "ac_yjxd_rank_icon4.png", {anchorCcp=ccp(0, 0.5)})
            G_addWrapLb(ranksmall, ccp(ranksmall:getContentSize().width/2, ranksmall:getContentSize().height/2 - 4), getlocal(idx+1), 24, 0, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
        end 
        
        -- 玩家名字 
        G_addWrapLb(bkg, ccp(200, 60), self.allrankList[self.tableIndex][1][idx+1].name, 20, 0, {anchorCcp=ccp(0, 0.5), lbType="left"})

        -- 玩家积分
        local iconsp = G_addSp(bkg, ccp(200, 30), "acYjxd_item3.png", {anchorCcp=ccp(0, 0.5)})
        iconsp:setScale(0.5)
        G_addWrapLb(bkg, ccp(260, 30), getlocal(self.allrankList[self.tableIndex][1][idx+1].value), 20, 0, {anchorCcp=ccp(0, 0.5), lbType="left"})

        -- 阵容文本 
        G_addWrapLb(bkg, ccp(bkg:getContentSize().width -  30, 70), getlocal("ac_yjxd_rank_troops"), G_getLS(20, 16), 0, {anchorCcp=ccp(1, 0.5), lbType="right"})
        -- 阵容按钮
        local function showForce()

            if self.tableIndex == 1 then
                if self.showTroopsIndex1 == idx then
                    self.showTroopsIndex1 = -1
                else
                    self.showTroopsIndex1 = idx
                end
            elseif self.tableIndex == 2 then
                if self.showTroopsIndex2 == idx then
                    self.showTroopsIndex2 = -1
                else
                    self.showTroopsIndex2 = idx
                end
            elseif self.tableIndex == 3 then
                if self.showTroopsIndex3 == idx then
                    self.showTroopsIndex3 = -1
                else
                    self.showTroopsIndex3 = idx
                end

            elseif self.tableIndex == 4 then
                if self.showTroopsIndex4 == idx then
                    self.showTroopsIndex4 = -1
                else
                    self.showTroopsIndex4 = idx
                end
            end
            self:updateUI()
        end
        local forceBtn = G_addBtn(bkg, self.layerNum, ccp(bkg:getContentSize().width -  50, 30), "", "ac_yjxd_rank_arrow.png", "ac_yjxd_rank_arrow.png", showForce, {anchorCcp=ccp(0.5,0.5), childNum=2, touchNum = 2})
        --详情节点
        if self.tableIndex == 1 then
            if self.showTroopsIndex1 == idx then
                forceBtn:setRotation(180)
                local forcebg =  LuaCCScale9Sprite:createWithSpriteFrameName("ac_yjxd_rank_soliderdetailBG.png", CCRect(172, 46, 2, 1),function()end)
                forcebg:setContentSize(CCSize(630, 150))
                forcebg:setPosition(ccp(320, 75))
                cell:addChild(forcebg)

                for i =1, SizeOfTable(self.allrankList[self.tableIndex][1][idx+1].ships) do
                    local tid = tonumber(RemoveFirstChar(self.allrankList[self.tableIndex][1][idx+1].ships[i][1]))
                    local shipTb = tankCfg[tid]
                    tid = GetTankOrderByTankId(tid)  
                    local path = "boatImage/pressedPkg/newBoat/boat"..tid.."Image"
                    G_ap(path, 1)
                    local shipsp = tankVoApi:getFleetPicSp(self.allrankList[self.tableIndex][1][idx+1].ships[i][1], nil, 4, nil, nil, true)
                    forcebg:addChild(shipsp)
                    shipsp:setScale(0.4)
                    local height = 110
                    if i > 9 then 
                        height = 38
                    end
                    local width  
                    if i <=  9 then
                        width = 40 + 70 * (i -1)
                    else
                        width = 40 + 70 * ((i- 9) -1)
                    end
                    shipsp:setPosition(ccp(width, height))

                end
            end
        elseif self.tableIndex == 2 then
            if self.showTroopsIndex2 == idx then
                forceBtn:setRotation(180)
                local forcebg =  LuaCCScale9Sprite:createWithSpriteFrameName("ac_yjxd_rank_soliderdetailBG.png", CCRect(172, 46, 2, 1),function()end)
                forcebg:setContentSize(CCSize(630, 150))
                forcebg:setPosition(ccp(320, 47))
                cell:addChild(forcebg)

                for i =1, SizeOfTable(self.allrankList[self.tableIndex][1][idx+1].ships) do
                    local tid = tonumber(RemoveFirstChar(self.allrankList[self.tableIndex][1][idx+1].ships[i][1]))
                    local shipTb = tankCfg[tid]
                    tid = GetTankOrderByTankId(tid)  
                    local path = "boatImage/pressedPkg/newBoat/boat"..tid.."Image"
                    G_ap(path, 1)
                    local shipsp = tankVoApi:getFleetPicSp(self.allrankList[self.tableIndex][1][idx+1].ships[i][1], nil, 4, nil, nil, true)
                    forcebg:addChild(shipsp)
                    shipsp:setScale(0.4)
                    local height = 110
                    if i > 9 then 
                        height = 38
                    end
                    local width  
                    if i <=  9 then
                        width = 40 + 70 * (i -1)
                    else
                        width = 40 + 70 * ((i- 9) -1)
                    end
                    shipsp:setPosition(ccp(width, height))

                end
           
            end
        elseif self.tableIndex == 3 then
            if self.showTroopsIndex3 == idx then
                forceBtn:setRotation(180)
                local forcebg =  LuaCCScale9Sprite:createWithSpriteFrameName("ac_yjxd_rank_soliderdetailBG.png", CCRect(172, 46, 2, 1),function()end)
                forcebg:setContentSize(CCSize(630, 150))
                forcebg:setPosition(ccp(320, 75))
                cell:addChild(forcebg)


                for i =1, SizeOfTable(self.allrankList[self.tableIndex][1][idx+1].ships) do
                    local tid = tonumber(RemoveFirstChar(self.allrankList[self.tableIndex][1][idx+1].ships[i][1]))
                    local shipTb = tankCfg[tid]
                    tid = GetTankOrderByTankId(tid)  
                    local path = "boatImage/pressedPkg/newBoat/boat"..tid.."Image"
                    G_ap(path, 1)
                    local shipsp = tankVoApi:getFleetPicSp(self.allrankList[self.tableIndex][1][idx+1].ships[i][1], nil, 4, nil, nil, true)
                    forcebg:addChild(shipsp)
                    shipsp:setScale(0.4)
                    local height = 110
                    if i > 9 then 
                        height = 38
                    end
                    local width  
                    if i <=  9 then
                        width = 40 + 70 * (i -1)
                    else
                        width = 40 + 70 * ((i- 9) -1)
                    end
                    shipsp:setPosition(ccp(width, height))

                end
           
            end

        elseif self.tableIndex == 4 then
            if self.showTroopsIndex4 == idx then
                forceBtn:setRotation(180)
                local forcebg =  LuaCCScale9Sprite:createWithSpriteFrameName("ac_yjxd_rank_soliderdetailBG.png", CCRect(172, 46, 2, 1),function()end)
                forcebg:setContentSize(CCSize(630, 150))
                forcebg:setPosition(ccp(320, 75))
                cell:addChild(forcebg)

                for i =1, SizeOfTable(self.allrankList[self.tableIndex][1][idx+1].ships) do
                    local tid = tonumber(RemoveFirstChar(self.allrankList[self.tableIndex][1][idx+1].ships[i][1]))
                    local shipTb = tankCfg[tid]
                    tid = GetTankOrderByTankId(tid)  
                    local path = "boatImage/pressedPkg/newBoat/boat"..tid.."Image"
                    G_ap(path, 1)
                    local shipsp = tankVoApi:getFleetPicSp(self.allrankList[self.tableIndex][1][idx+1].ships[i][1], nil, 4, nil, nil, true)
                    forcebg:addChild(shipsp)
                    shipsp:setScale(0.4)
                    local height = 110
                    if i > 9 then 
                        height = 38
                    end
                    local width  
                    if i <=  9 then
                        width = 40 + 70 * (i -1)
                    else
                        width = 40 + 70 * ((i- 9) -1)
                    end
                    shipsp:setPosition(ccp(width, height))

                end
           
            end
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



function acYjxdRankDialog:addTabBtn()
    local vo = acYjxdVoApi:getAcVo()
    local cfg = vo.acCfg
    for i = 1, 4 do
        local tabBtn = CCMenu:create()
        local tabBtnItem
        tabBtnItem = CCMenuItemImage:create("ac_yjxd_tab_click.png", "ac_yjxd_tab_click.png","ac_yjxd_tab_enable.png")
        tabBtnItem:setPosition(0,0)
        tabBtnItem:setScale(0.8)
        tabBtn:addChild(tabBtnItem)
        tabBtnItem:setTag(i)
        tabBtnItem:setAnchorPoint(CCPointMake(0,0))
        local function tabClick()
            self.tableIndex = i
            local score = 0
            if self.allrankList[self.tableIndex][2].value ~= nil then
                if self.allrankList[self.tableIndex][2].value == 0 and vo.themeId >= self.tableIndex then
                    if vo.themeScore["t"..self.tableIndex] == nil then
                        score = 0
                    else
                        score =  vo.themeScore["t"..self.tableIndex][1]
                    end
                else
                    score = self.allrankList[self.tableIndex][2].value
                end
            end

            if self.allrankList[self.tableIndex][2].value == nil and vo.themeId >= self.tableIndex then
                if vo.themeScore["t"..self.tableIndex] == nil then
                    score = 0
                else
                    score =  vo.themeScore["t"..self.tableIndex][1]
                end
            end
        
            local rank = 0
            if self.allrankList[self.tableIndex][2].value ~= nil then
                rank = self.allrankList[self.tableIndex][2].myrank
            end
        
            local timeStr = activityVoApi:getActivityTimeStr(vo.st + 86400 * (self.tableIndex -1) *2 ,vo.st + 86400 * self.tableIndex *2)
            if tolua.cast(self.myScore,"CCLabelTTF") then
                self.myScore:setString(getlocal("ac_yjxd_rank_myscore",{score}))
            end
        
            if tolua.cast(self.myRank,"CCLabelTTF") then
                self.myRank:setString(getlocal("ac_yjxd_rank_myrank",{rank}))
            end
            local endstr = getlocal("ac_rank_end_time",{timeStr})
            if tolua.cast(self.titleEnd,"CCLabelTTF") then
                self.titleEnd:setString(getlocal(endstr))
            end
            for k,v in pairs(self.allTabs) do
                if v:getTag() == self.tableIndex then
                   v:setEnabled(false)
                    if  k == 1 then
                        self.bgLayer1:setVisible(true) 
                        self.bgLayer2:setVisible(false)
                        self.bgLayer3:setVisible(false) 
                        self.bgLayer4:setVisible(false) 

                        self.bgLayer1:setPositionX(0)
                        self.bgLayer2:setPositionX(9999)
                        self.bgLayer3:setPositionX(9999)
                        self.bgLayer4:setPositionX(9999)
                        if self.tv1 == nil then
                            local function tvCallBack(...)
                                return self:eventHandler(...)
                            end
                            local hd = LuaEventHandler:createHandler(tvCallBack)
                            self.tv1 = LuaCCTableView:createWithEventHandler(hd,CCSizeMake(640, G_VisibleSizeHeight - 380),nil)
                            self.tv1:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
                            self.tv1:setPosition(ccp(0,155))
                            self.bgLayer1:addChild(self.tv1,2)
                        end

                    elseif  k == 2 then
                        self.bgLayer2:setVisible(true) 
                        self.bgLayer1:setVisible(false)
                        self.bgLayer3:setVisible(false) 
                        self.bgLayer4:setVisible(false)

                        self.bgLayer2:setPositionX(0)
                        self.bgLayer1:setPositionX(9999)
                        self.bgLayer3:setPositionX(9999)
                        self.bgLayer4:setPositionX(9999)
                        if self.tv2 == nil then
                            local function tvCallBack(...)
                                return self:eventHandler(...)
                            end
                            local hd = LuaEventHandler:createHandler(tvCallBack)
                            self.tv2 = LuaCCTableView:createWithEventHandler(hd,CCSizeMake(640, G_VisibleSizeHeight - 380),nil)
                            self.tv2:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
                            self.tv2:setPosition(ccp(0,155))
                            self.bgLayer2:addChild(self.tv2,2)
                        end 
                    elseif  k == 3 then
                        self.bgLayer3:setVisible(true) 
                        self.bgLayer1:setVisible(false)
                        self.bgLayer2:setVisible(false)  
                        self.bgLayer4:setVisible(false) 

                        self.bgLayer3:setPositionX(0)
                        self.bgLayer2:setPositionX(9999)
                        self.bgLayer1:setPositionX(9999)
                        self.bgLayer4:setPositionX(9999)
                        if self.tv3 == nil then
                            local function tvCallBack(...)
                                return self:eventHandler(...)
                            end
                            local hd = LuaEventHandler:createHandler(tvCallBack)
                            self.tv3 = LuaCCTableView:createWithEventHandler(hd,CCSizeMake(640, G_VisibleSizeHeight - 380),nil)
                            self.tv3:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
                            self.tv3:setPosition(ccp(0,155))
                            self.bgLayer3:addChild(self.tv3,2)
                        end
                    elseif  k == 4 then
                        self.bgLayer3:setVisible(false) 
                        self.bgLayer1:setVisible(false)
                        self.bgLayer2:setVisible(false)  
                        self.bgLayer4:setVisible(true)

                        self.bgLayer4:setPositionX(0)
                        self.bgLayer2:setPositionX(9999)
                        self.bgLayer1:setPositionX(9999)
                        self.bgLayer3:setPositionX(9999)
                        if self.tv4 == nil then
                            local function tvCallBack(...)
                                return self:eventHandler(...)
                            end
                            local hd = LuaEventHandler:createHandler(tvCallBack)
                            self.tv4 = LuaCCTableView:createWithEventHandler(hd,CCSizeMake(640, G_VisibleSizeHeight - 380),nil)
                            self.tv4:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
                            self.tv4:setPosition(ccp(0,155))
                            self.bgLayer4:addChild(self.tv4,2)
                        end
                        
                    end
                else
                   v:setEnabled(true)
                end
            end
            self:setBtnState()
        end
        tabBtnItem:registerScriptTapHandler(tabClick)
        local btnstr = "ac_yjxd_rank_tab_"..i
        local btnlb = G_addWrapLb(tabBtnItem, ccp(tabBtnItem:getContentSize().width /2, tabBtnItem:getContentSize().height /2), getlocal(btnstr), G_getLS(22, 18), tabBtnItem:getContentSize().width, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
        tabBtn:setPosition(5+ (i-1) * 160, G_VisibleSizeHeight-140)
        tabBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
        tabBtn:setBSwallowsTouches(true)
        if self.tableIndex == i then
            tabBtnItem:setEnabled(false)
        else
            tabBtnItem:setEnabled(true)
        end
        self.allTabs[i] = tabBtnItem
        self.bgLayer:addChild(tabBtn)
    end
end

function acYjxdRankDialog:updateUI()
    local vo = acYjxdVoApi:getAcVo()
    local cfg = vo.acCfg
    if self:checkCanRefresh() == false then
        do return end
    end
    if self.tableIndex == 1 then
        if self.tv1 then
            local recordPoint=self.tv1:getRecordPoint()
            if self.showTroopsIndex1 >= 0 and self.addStand1 == false then
                recordPoint.y = recordPoint.y - 150
                self.addStand1 = true
            elseif self.showTroopsIndex1 < 0 and self.addStand1 == true then
                recordPoint.y = recordPoint.y +150
                self.addStand1 = false
            end
            self.tv1:reloadData()
            self.tv1:recoverToRecordPoint(recordPoint)
        end
    elseif self.tableIndex == 2 then
        if self.tv2 then
            local recordPoint=self.tv2:getRecordPoint()
            if self.showTroopsIndex2 >= 0 and self.addStand2 == true then
                recordPoint.y = recordPoint.y - 150
                self.addStand2 = false
            elseif self.addStand2 == false then
                recordPoint.y = recordPoint.y +150
                self.addStand2 = true
            end
            self.tv2:reloadData()
            self.tv2:recoverToRecordPoint(recordPoint)
        end
    elseif self.tableIndex == 3 then
        if self.tv3 then
            local recordPoint=self.tv3:getRecordPoint()
            if self.showTroopsIndex3 >= 0 and self.addStand3 == true then
                recordPoint.y = recordPoint.y - 150
                self.addStand3 = false
            elseif self.addStand3 == false then
                recordPoint.y = recordPoint.y +150
                self.addStand3 = true
            end
            self.tv3:reloadData()
            self.tv3:recoverToRecordPoint(recordPoint)
        end
    elseif self.tableIndex == 4 then
        if self.tv4 then
            local recordPoint=self.tv4:getRecordPoint()
            if self.showTroopsIndex4 >= 0 and self.addStand4 == true then
                recordPoint.y = recordPoint.y - 150
                self.addStand4 = false
            elseif self.addStand4 == false then
                recordPoint.y = recordPoint.y +150
                self.addStand4 = true
            end
            self.tv4:reloadData()
            self.tv4:recoverToRecordPoint(recordPoint)
        end
    end
end

function acYjxdRankDialog:tick()
    local vo = acYjxdVoApi:getAcVo()
    local cfg = vo.acCfg
    local time = vo.st + self.tableIndex * 2 * 86400 - base.serverTime
    if time < 0 then
        time = 0
    end
    if tolua.cast(self.lasttimeLb,"CCLabelTTF") then
        if time > 0 then
            self.lasttimeLb:setString(getlocal("ac_yjxd_rank_myendtime",{GetTimeStrWithMinUnit(time)}))
            self.lasttimeLb:setColor(ccc3(255, 255 , 255))
        else
            self.lasttimeLb:setString(getlocal("activity_ljczsjb_desc3"))
            self.lasttimeLb:setColor(ccc3(249, 78 , 65))
        end
    end
end


function acYjxdRankDialog:setBtnState()
    local vo = acYjxdVoApi:getAcVo()
    local cfg = vo.acCfg
    if self.allrankList[self.tableIndex][2] ~= nil then
        if  self.allrankList[self.tableIndex][2].myrank ~= nil and self.allrankList[self.tableIndex][2].myrank > 0 then
            if vo.themeScore["t"..self.tableIndex] ~= nil then
                if  vo.themeScore["t"..self.tableIndex][2] == 0 then
                    self.takeRewardbtn:setEnabled(true) 
                else
                    self.takeRewardbtn:setEnabled(false)
                end
            else
                self.takeRewardbtn:setEnabled(false)
            end

        else
            self.takeRewardbtn:setEnabled(false)
        end

    else
        self.takeRewardbtn:setEnabled(false)
    end
    if base.serverTime - vo.st < self.tableIndex * 2 * 86400 then
        self.takeRewardbtn:setEnabled(false)
    end

end

function acYjxdRankDialog:dispose()
    self.tableIndex = nil 
    for k,v in pairs(self.allTabs) do
        self.allTabs[k] = nil
    end
    self.allTabs = nil

    self.bgLayer1 = nil
    self.bgLayer2 = nil
    self.bgLayer3 = nil
    self.bgLayer4 = nil
    self.tv1 = nil 
    self.tv2 = nil 
    self.tv3 = nil
    self.tv4 = nil
    self.addStand1 = nil 
    self.addStand2 = nil
    self.addStand3 = nil
    self.addStand4 = nil
    self.showTroopsIndex1 = nil
    self.showTroopsIndex2 = nil
    self.showTroopsIndex3 = nil
    self.showTroopsIndex4 = nil 
    self.takeRewardbtn = nil 
    self.allrankList = nil
    self.myRank = nil 
    self.myScore = nil
    self.titleEnd = nil
    self.lasttimeLb = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
    
end