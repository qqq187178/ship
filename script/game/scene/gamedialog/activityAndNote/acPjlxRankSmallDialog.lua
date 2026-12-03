--叛军来袭排行榜小弹板  add by wangdongqi [2021/08/24]
acPjlxRankSmallDialog = smallDialog:new()

function acPjlxRankSmallDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	nc.dialogLayer = nil
    self.allTabs = {}
	return nc
end

function acPjlxRankSmallDialog:init(layerNum, rankIndex)
    self.layerNum = layerNum
    self.rankIndex = rankIndex 
    self.tableIndex = 1
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png", CCRect(268, 50, 1, 1), function()end)
    self.dialogLayer = CCLayer:create()
    dialogBg:setTouchPriority(-(layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true);
    self.bgLayer = dialogBg
    self.bgSize = CCSizeMake(530, 760)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    
    -- 背景遮罩
    local function touchLuaSpr()
        self:close()
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum - 1) * 20 - 1)
    local rect = CCSizeMake(640, G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1);
    sceneGame:addChild(self.dialogLayer, layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    self.dialogLayer:addChild(self.bgLayer, 2);
    self.dialogLayer:setTouchPriority(-(layerNum - 1) * 20 - 1)

    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",touchLuaSpr,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width - 20,self.bgSize.height - 10))
    dialogBg:addChild(closeBtn)
    
    --------------------------------------------------
    local titleLb = GetTTFLabel(getlocal("ac_pjlx_rank_title"), 24)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(titleLb)
    titleLb:setPosition(ccp(self.bgLayer:getContentSize().width / 2, self.bgLayer:getContentSize().height - 25))
    self:addTabBtn()

    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(tvCallBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd,CCSizeMake(520, 490),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(0,160))
    self.bgLayer:addChild(self.tv,5)

    -- 添加底部

    local vo = acPjlxVoApi:getAcVo()
    local cfg = vo.acCfg
    self.canJoinRankLb = G_addWrapLb(self.bgLayer, ccp(265, 135), getlocal("ac_pjlx_ranklimit_person",{cfg.prLimit}), G_getLS(18, 16), 470, {anchorCcp=ccp(0.5, 0.5), lbType="center",fColor = ccc3(168, 236, 249)}) 
    local bottomBg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_pjlx_rank_bg_light.png",CCRect(14, 14, 1, 1),function()end)
    bottomBg:setContentSize(CCSizeMake(516, 90))
    bottomBg:setPosition(ccp(530 / 2 , 70));
    self.bgLayer:addChild(bottomBg)

    self.numlb =  G_addWrapLb(bottomBg, ccp(490, 60), getlocal("ac_pjlx_jifen",{vo.tscore[self.rankIndex]}), 18, 0, {anchorCcp=ccp(1, 0.5), lbType="right"}) 
    self.rankCanRewardLb = G_addWrapLb(self.bgLayer, ccp(30, 55), getlocal("ac_pjlx_can_reward",{cfg.srScoreLimit}), G_getLS(20, 16),500, {anchorCcp=ccp(0, 0.5), lbType="left"}) 
    local rank = self:getshowRank()
    local rankstr
    if rank > 0 then
        rankstr = getlocal("ac_pjlx_rank_person",{rank})
    else
        rankstr = getlocal("ac_pjlx_zwsb")
    end
    self.rankLb = G_addWrapLb(self.bgLayer, ccp(30, 85), rankstr, G_getLS(20, 16), 0, {anchorCcp=ccp(0, 0.5), lbType="left"}) 
    if  self.tableIndex == 1 then
        self.rankCanRewardLb:setVisible(false)
    end

end

function acPjlxRankSmallDialog:eventHandler(handler,fn,idx,cel)
    local vo = acPjlxVoApi:getAcVo()
    if fn=="numberOfCellsInTableView" then
        if self.rankIndex ==1 then
            if self.tableIndex == 1 then
                return #vo.rankingList.r1
            else
                return #vo.serverRankingList.r1
            end
        elseif self.rankIndex ==2 then
            if self.tableIndex == 1 then
                return #vo.rankingList.r2
            else
                return #vo.serverRankingList.r2
            end
        elseif self.rankIndex ==3 then
            if self.tableIndex == 1 then
                return #vo.rankingList.r3
            else
                return #vo.serverRankingList.r3
            end
        elseif self.rankIndex == 4 then
            if self.tableIndex == 1 then
                return #vo.rankingList.r4
            else
                return #vo.serverRankingList.r4
            end
        end
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(520, 80)
    elseif fn=="tableCellAtIndex" then

        local cell=CCTableViewCell:new()
        cell:autorelease()
        if self.tableIndex == 1 then
            -- 背景
            local function touchLuaSpr()    
            end
            local backBgStr = "ac_pjlx_rank_bg_deep.png"


            local backBg =LuaCCScale9Sprite:createWithSpriteFrameName(backBgStr,CCRect(14, 14, 1, 1),touchLuaSpr)
            backBg:setContentSize(CCSizeMake(516, 72))
            backBg:setPosition(ccp(530 / 2 , 40));
            cell:addChild(backBg)

            --前三名特殊
            local rankbgstr = "ac_pjlx_rank_bg1.png"
            if idx == 1 then
                rankbgstr = "ac_pjlx_rank_bg2.png"
            elseif idx == 2 then
                rankbgstr = "ac_pjlx_rank_bg3.png"
            end 
            if idx == 0 or idx == 1 or idx ==2 then
                local rankBg = G_addSp(backBg, ccp(0, 36), rankbgstr, {anchorCcp=ccp(0, 0.5)})
                local rank = idx +1
                local rankicon = "common_rank"..rank.."Icon.png"
                G_addSp(rankBg, ccp(20, 36), rankicon, {anchorCcp=ccp(0, 0.5)})
            else
                local ranksmall = G_addSp(backBg, ccp(30, 36), "common_rank4Icon.png", {anchorCcp=ccp(0, 0.5)})
                G_addWrapLb(ranksmall, ccp(ranksmall:getContentSize().width/2, ranksmall:getContentSize().height/2 - 4), getlocal(idx+1), 24, 0, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
            end
            if self.rankIndex ==1 then
                G_addWrapLb(backBg, ccp(100, backBg:getContentSize().height/2), getlocal(vo.rankingList.r1[idx +1][4]), 20, 0, {anchorCcp=ccp(0, 0.5), lbType="left",fColor = ccc3(168, 236, 249)})
                G_addWrapLb(backBg, ccp(480, backBg:getContentSize().height/2), getlocal("ac_pjlx_jifen",{vo.rankingList.r1[idx +1][3]}), 20, 0, {anchorCcp=ccp(1, 0.5), lbType="right"})
            elseif self.rankIndex ==2 then
                G_addWrapLb(backBg, ccp(100, backBg:getContentSize().height/2), getlocal(vo.rankingList.r2[idx +1][4]), 20, 0, {anchorCcp=ccp(0, 0.5), lbType="left",fColor = ccc3(168, 236, 249)})
                G_addWrapLb(backBg, ccp(480, backBg:getContentSize().height/2), getlocal("ac_pjlx_jifen", {vo.rankingList.r2[idx +1][3]}), 20, 0, {anchorCcp=ccp(1, 0.5), lbType="right"})
             elseif self.rankIndex ==3 then
                G_addWrapLb(backBg, ccp(100, backBg:getContentSize().height/2), getlocal(vo.rankingList.r3[idx +1][4]), 20, 0, {anchorCcp=ccp(0, 0.5), lbType="left",fColor = ccc3(168, 236, 249)})
                G_addWrapLb(backBg, ccp(480, backBg:getContentSize().height/2), getlocal("ac_pjlx_jifen", {vo.rankingList.r3[idx +1][3]}), 20, 0, {anchorCcp=ccp(1, 0.5), lbType="right"})
             elseif self.rankIndex == 4 then
                G_addWrapLb(backBg, ccp(100, backBg:getContentSize().height/2), getlocal(vo.rankingList.r4[idx +1][4]), 20, 0, {anchorCcp=ccp(0, 0.5), lbType="left",fColor = ccc3(168, 236, 249)})
                G_addWrapLb(backBg, ccp(480, backBg:getContentSize().height/2), getlocal("ac_pjlx_jifen", {vo.rankingList.r4[idx +1][3]}), 20, 0, {anchorCcp=ccp(1, 0.5), lbType="right"})
             end
        elseif self.tableIndex == 2 then
            local function touchLuaSpr()    
            end
            local backBgStr = "ac_pjlx_rank_bg_deep.png"


            local backBg =LuaCCScale9Sprite:createWithSpriteFrameName(backBgStr,CCRect(14, 14, 1, 1),touchLuaSpr)
            backBg:setContentSize(CCSizeMake(516, 72))
            backBg:setPosition(ccp(530 / 2 , 40));
            cell:addChild(backBg)

             --前三名特殊
             local rankbgstr = "ac_pjlx_rank_bg1.png"
             if idx == 1 then
                 rankbgstr = "ac_pjlx_rank_bg2.png"
             elseif idx == 2 then
                 rankbgstr = "ac_pjlx_rank_bg3.png"
             end 
             if idx == 0 or idx == 1 or idx ==2 then
                 local rankBg = G_addSp(backBg, ccp(0, 36), rankbgstr, {anchorCcp=ccp(0, 0.5)})
                 local rank = idx +1
                 local rankicon = "common_rank"..rank.."Icon.png"
                 G_addSp(rankBg, ccp(20, 36), rankicon, {anchorCcp=ccp(0, 0.5)})
             else
                 local ranksmall = G_addSp(backBg, ccp(30, 36), "common_rank4Icon.png", {anchorCcp=ccp(0, 0.5)})
                 G_addWrapLb(ranksmall, ccp(ranksmall:getContentSize().width/2, ranksmall:getContentSize().height/2 - 4), getlocal(idx+1), 24, 0, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
             end
             if self.rankIndex ==1 then
                 G_addWrapLb(backBg, ccp(100, backBg:getContentSize().height/2), getlocal(vo.serverRankingList.r1[idx +1][1]), 20, 0, {anchorCcp=ccp(0, 0.5), lbType="left",fColor = ccc3(168, 236, 249)})
                 G_addWrapLb(backBg, ccp(480, backBg:getContentSize().height/2), getlocal("ac_pjlx_jifen",{vo.serverRankingList.r1[idx +1][2]}), 20, 0, {anchorCcp=ccp(1, 0.5), lbType="right"})
             elseif self.rankIndex ==2 then
                 G_addWrapLb(backBg, ccp(100, backBg:getContentSize().height/2), getlocal(vo.serverRankingList.r2[idx +1][1]), 20, 0, {anchorCcp=ccp(0, 0.5), lbType="left",fColor = ccc3(168, 236, 249)})
                 G_addWrapLb(backBg, ccp(480, backBg:getContentSize().height/2), getlocal("ac_pjlx_jifen",{vo.serverRankingList.r2[idx +1][2]}), 20, 0, {anchorCcp=ccp(1, 0.5), lbType="right"})
              elseif self.rankIndex ==3 then
                 G_addWrapLb(backBg, ccp(100, backBg:getContentSize().height/2), getlocal(vo.serverRankingList.r3[idx +1][1]), 20, 0, {anchorCcp=ccp(0, 0.5), lbType="left",fColor = ccc3(168, 236, 249)})
                 G_addWrapLb(backBg, ccp(480, backBg:getContentSize().height/2), getlocal("ac_pjlx_jifen",{vo.serverRankingList.r3[idx +1][2]}), 20, 0, {anchorCcp=ccp(1, 0.5), lbType="right"})
              elseif self.rankIndex == 4 then
                 G_addWrapLb(backBg, ccp(100, backBg:getContentSize().height/2), getlocal(vo.serverRankingList.r4[idx +1][1]), 20, 0, {anchorCcp=ccp(0, 0.5), lbType="left",fColor = ccc3(168, 236, 249)})
                 G_addWrapLb(backBg, ccp(480, backBg:getContentSize().height/2), getlocal("ac_pjlx_jifen", {vo.serverRankingList.r4[idx +1][2]}), 20, 0, {anchorCcp=ccp(1, 0.5), lbType="right"})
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


function acPjlxRankSmallDialog:addTabBtn()
    for i = 1, 2 do
        local tabBtn = CCMenu:create()
        local tabBtnItem
        tabBtnItem = CCMenuItemImage:create("ac_pjlx_rank_tabbtn.png", "ac_pjlx_rank_tabbtn.png","ac_pjlx_rank_tabbtnl.png")
        tabBtnItem:setPosition(0,0)
        tabBtnItem:setScale(0.8)
        tabBtn:addChild(tabBtnItem)
        tabBtnItem:setTag(i)
        tabBtnItem:setAnchorPoint(CCPointMake(0,0))
        local function tabClick()
            self.tableIndex = i
            if self and self.tv ~= nil then 
                self.tv:reloadData()
            end
            self:updataUI()
            for k,v in pairs(self.allTabs) do
                if v:getTag() == self.tableIndex then
                   v:setEnabled(false)
                else
                   v:setEnabled(true)
                end
            end
        end
        tabBtnItem:registerScriptTapHandler(tabClick)
        local btnstr = "ac_pjlx_rank_tab_"..i
        local btnlb = G_addWrapLb(tabBtnItem, ccp(tabBtnItem:getContentSize().width /2, tabBtnItem:getContentSize().height /2), getlocal(btnstr), G_getLS(22, 18), tabBtnItem:getContentSize().width, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
        tabBtn:setPosition(25+(i-1) * 240, self.bgSize.height -110)
        tabBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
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

function acPjlxRankSmallDialog:updataUI()
    local vo = acPjlxVoApi:getAcVo()
    local cfg = vo.acCfg
    if  self.tableIndex == 1 then
        local rank = self:getshowRank()
        local rankstr
        if rank > 0 then
            rankstr = getlocal("ac_pjlx_rank_person",{rank})
        else
            rankstr = getlocal("ac_pjlx_zwsb")
        end
        self.rankCanRewardLb:setVisible(false)
        self.canJoinRankLb:setString(getlocal("ac_pjlx_ranklimit_person",{cfg.prLimit}))
        self.rankLb:setString(rankstr)
        self.numlb:setString(getlocal("ac_pjlx_jifen", {vo.tscore[self.rankIndex]}))
    else
        local rank = self:getshowSeverRank()
        local rankstr
        if rank > 0 then
            rankstr = getlocal("ac_pjlx_rank_sever",{rank})
        else
            rankstr = getlocal("ac_pjlx_zwsb")
        end
        self.canJoinRankLb:setString(getlocal("ac_pjlx_ranklimit_sever",{cfg.rLimit}))
        self.rankLb:setString(rankstr)
        self.rankCanRewardLb:setVisible(true)
        self.numlb:setString(getlocal("ac_pjlx_jifen", {vo.score[self.rankIndex]}))

    end
end


function acPjlxRankSmallDialog:getshowRank()
    local vo = acPjlxVoApi:getAcVo()
    local rank = 0
    for k,v in pairs(vo.rankingList["r"..self.rankIndex]) do
        if v[5] == playerVoApi:getUid() then
            rank = k
        end
    end
    return rank
end

function acPjlxRankSmallDialog:getshowSeverRank()
    local vo = acPjlxVoApi:getAcVo()
    local rank = 0
    for k,v in pairs(vo.serverRankingList["r"..self.rankIndex]) do
        if v[1] == base.curZoneID then
            rank = k
        end
    end
    return rank
end

function acPjlxRankSmallDialog:dispose()
    self.tableIndex = nil 
    self.rankIndex = nil 
    self.canJoinRankLb = nil
    self.rankCanRewardLb = nil
    self.rankLb = nil
    self.numlb  = nil 
    self.callback = nil
    for k,v in pairs(self.allTabs) do
        self.allTabs[k]=nil
    end
    self.allTabs=nil
    if self.dialogLayer ~= nil  and tolua.cast(self.dialogLayer,"CCLayer") then
		self.dialogLayer:removeFromParentAndCleanup(true)
		self.dialogLayer=nil
	end
	self = nil
end