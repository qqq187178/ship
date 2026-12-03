--叛军来袭奖励预览小弹板  add by wangdongqi [2021/08/24]
acPjlxRewardSmallDialog = smallDialog:new()

function acPjlxRewardSmallDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	nc.dialogLayer = nil
    self.allTabs = {}
    G_ap("public/dockRefit/dockRefitImage2")
	return nc
end

function acPjlxRewardSmallDialog:init(layerNum, rewardIndex)
    self.layerNum = layerNum
    self.rewardIndex = rewardIndex
    self.tableIndex = 1
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png", CCRect(268, 50, 1, 1), function()end)
    self.dialogLayer = CCLayer:create()
    dialogBg:setTouchPriority(-(layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true);
    self.bgLayer = dialogBg
    self.bgSize = CCSizeMake(530, 640)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    
    -- 背景遮罩
    local function touchLuaSpr()
        self:close()
    end

    local topBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr)
	topBg:setTouchPriority(-(layerNum-1)*20-6)
	local rect=CCSizeMake(G_VisibleSizeWidth,220)
    if G_isIPad(1,2) == 1 then
        rect=CCSizeMake(G_VisibleSizeWidth,120)
    end
	topBg:setContentSize(rect)
	topBg:setOpacity(0)
	topBg:setPosition(ccp(G_VisibleSizeWidth /2 - 60 ,G_VisibleSizeHeight - 400))
    if G_isIPad(1,2) == 1 then
        topBg:setPosition(ccp(G_VisibleSizeWidth /2 - 60 ,G_VisibleSizeHeight - 300))
    end
	dialogBg:addChild(topBg)

    local bottomBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr)
	bottomBg:setTouchPriority(-(self.layerNum-1)*20-6)
	local rect=CCSizeMake(G_VisibleSizeWidth,420)
    if G_isIPad(1,2) == 1 then
        rect=CCSizeMake(G_VisibleSizeWidth,320)
    end
	bottomBg:setContentSize(rect)
	bottomBg:setOpacity(0)
	bottomBg:setPosition(ccp(G_VisibleSizeWidth /2 - 40 ,-200))
	dialogBg:addChild(bottomBg)

    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum - 1) * 20 - 2)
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
    local titleLb = GetTTFLabel(getlocal("ac_pjlx_reward_title"), 24)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(titleLb)
    titleLb:setPosition(ccp(self.bgLayer:getContentSize().width / 2, self.bgLayer:getContentSize().height - 25))
    self:addTabBtn()
    local vo=acPjlxVoApi:getAcVo()

    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(tvCallBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd,CCSizeMake(520, 510),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(0,20))
    self.bgLayer:addChild(self.tv,5)

end

function acPjlxRewardSmallDialog:eventHandler(handler,fn,idx,cel)
    local vo = acPjlxVoApi:getAcVo()
    local cfg = vo.acCfg
    if fn=="numberOfCellsInTableView" then
        return self:getCellNum(idx)
    elseif fn=="tableCellSizeForIndex" then
        local cellHeight = self:getCellheight(idx)
        return  CCSizeMake(520, cellHeight)
    elseif fn=="tableCellAtIndex" then

        local cell=CCTableViewCell:new()
        cell:autorelease()
        if self.tableIndex == 1 then

            local cellHeight = self:getCellheight(idx)
            --顶部标题背景
            local titleBg = G_addSp(cell, ccp(265, cellHeight -10), "ac_pjlx_reward_titlebg.png", {anchorCcp=ccp(0.5, 1)})
            local titleStr = getlocal("ac_pjlx_sendre_title_"..idx+1)
            if vo and vo.version == 5 or vo.version == 6 or vo.version ==  7 or vo.version >=  8 then
                titleStr = getlocal("ac_pjlx_sendre_title_"..(idx+1).."_v"..vo.version)
                if vo.version == 6 then
                    titleStr = getlocal("ac_pjlx_sendre_title_"..(idx+1).."_v5")
                end
            end
            G_addWrapLb(titleBg, ccp(258, 18), titleStr, 20, titleBg:getContentSize().width - 40, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
            -- 背景
            local function touchLuaSpr()    
            end
            local backBgStr = "ac_pjlx_rank_bg_deep.png"


            local backBg =LuaCCScale9Sprite:createWithSpriteFrameName(backBgStr,CCRect(14, 14, 1, 1),touchLuaSpr)
            backBg:setContentSize(CCSizeMake(516, cellHeight - 50))
            backBg:setPosition(ccp(530 / 2 , (cellHeight - 10) / 2 - 20));
            cell:addChild(backBg)
            local rd 
            if  idx + 1 == 1 then
                rd = FormatItem(cfg.pool1, nil, true)
            else
                rd = FormatItem(cfg.pool2, nil, true)
            end
            for i = 1, #rd do
                local icon,iconScale
                local function checkTvScroll()
                    if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                        return true
                    else
                        return false
                    end
                end
                icon,iconScale = G_getItemIcon(rd[i],80,true,self.layerNum,checkTvScroll)
                icon:setTouchPriority(-(self.layerNum-1)*20-2)
                icon:setAnchorPoint(ccp(0,0.5))
                icon:setPosition(ccp(30 + math.fmod(i-1, 4)*120, backBg:getContentSize().height - (math.floor((i-1)/4))*100 - 60))
                backBg:addChild(icon)
                local numLabel = GetTTFLabel("x"..FormatNumber(math.ceil(rd[i].num)), 20 / iconScale)
                numLabel:setAnchorPoint(ccp(1, 0))
                numLabel:setPosition(G_getW(icon)-5, 5)
                icon:addChild(numLabel, 1)
    
                if rd[i].type == "p" then
                    G_showPropDetail2(rd[i].key,icon,nil,nil,self.layerNum,88,0)
                end
            end

        elseif self.tableIndex == 2 then
            local cellHeight = self:getCellheight(idx)
            local function touchLuaSpr()    
            end
            local backBgStr = "ac_pjlx_rank_bg_deep.png"


            local backBg =LuaCCScale9Sprite:createWithSpriteFrameName(backBgStr,CCRect(14, 14, 1, 1),touchLuaSpr)
            backBg:setContentSize(CCSizeMake(516, cellHeight - 10))
            backBg:setPosition(ccp(530 / 2 , (cellHeight - 10) / 2 ));
            cell:addChild(backBg)
            local titlebgstr = "ac_pjlx_rank_titlebg.png"
            local refreshBg 
            if idx == 0 then
                titlebgstr = "ac_pjlx_tap1_reward_one.png"
                refreshBg = LuaCCScale9Sprite:createWithSpriteFrameName(titlebgstr,CCRect(127, 14, 1, 1),touchLuaSpr)
                refreshBg:setContentSize(CCSizeMake(450, 28))
            elseif idx == 1 then
                titlebgstr = "ac_pjlx_tap1_reward_two.png"
                refreshBg = LuaCCScale9Sprite:createWithSpriteFrameName(titlebgstr,CCRect(92, 14, 1, 1),touchLuaSpr)
                refreshBg:setContentSize(CCSizeMake(400, 28))
            elseif idx == 2 then
                titlebgstr = "ac_pjlx_tap1_reward_three.png"
                refreshBg = LuaCCScale9Sprite:createWithSpriteFrameName(titlebgstr,CCRect(32, 14, 1, 1),touchLuaSpr)
                refreshBg:setContentSize(CCSizeMake(250, 28))
            else 
                refreshBg = LuaCCScale9Sprite:createWithSpriteFrameName(titlebgstr,CCRect(32, 14, 1, 1),touchLuaSpr)
                refreshBg:setContentSize(CCSizeMake(250, 28))
            end
            refreshBg:setPosition(ccp(265, cellHeight - 25))
            backBg:addChild(refreshBg)
            G_addWrapLb(refreshBg, ccp(refreshBg:getContentSize().width /2, 16), getlocal("ac_pjlx_severre_title_"..idx+1), G_getLS(20, 18), 220, {anchorCcp=ccp(0.5, 0.5), lbType="center"})

            local rd = FormatItem(cfg.rankList1[self.rewardIndex][idx+1].r, nil, true)
            for i = 1, #rd do
                local icon,iconScale
                local function checkTvScroll()
                    if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                        return true
                    else
                        return false
                    end
                end
                icon,iconScale = G_getItemIcon(rd[i],80,true,self.layerNum,checkTvScroll)
                icon:setTouchPriority(-(self.layerNum-1)*20-2)
                icon:setAnchorPoint(ccp(0,0.5))
                icon:setPosition(ccp(30 + math.fmod(i-1, 4)*120, backBg:getContentSize().height - (math.floor((i-1)/4))*100 - 90))
                backBg:addChild(icon)
                local numLabel = GetTTFLabel("x"..FormatNumber(math.ceil(rd[i].num)), 20 / iconScale)
                numLabel:setAnchorPoint(ccp(1, 0))
                numLabel:setPosition(G_getW(icon)-5, 5)
                icon:addChild(numLabel, 1)
    
                if rd[i].type == "p" then
                    G_showPropDetail2(rd[i].key,icon,nil,nil,self.layerNum,88,0)
                end
            end

        elseif self.tableIndex == 3 then
            local cellHeight = self:getCellheight(idx)
            --顶部标题背景
            local function touchLuaSpr()    
            end
            local backBgStr = "ac_pjlx_rank_bg_deep.png"


            local backBg =LuaCCScale9Sprite:createWithSpriteFrameName(backBgStr,CCRect(14, 14, 1, 1),touchLuaSpr)
            backBg:setContentSize(CCSizeMake(516, cellHeight - 10))
            backBg:setPosition(ccp(530 / 2 , (cellHeight - 10) / 2 ));
            cell:addChild(backBg)

            local titlebgstr = "ac_pjlx_rank_titlebg.png"
            local refreshBg 
            if idx == 0 then
                titlebgstr = "ac_pjlx_tap1_reward_one.png"
                refreshBg = LuaCCScale9Sprite:createWithSpriteFrameName(titlebgstr,CCRect(127, 14, 1, 1),touchLuaSpr)
                refreshBg:setContentSize(CCSizeMake(450, 28))
            elseif idx == 1 then
                titlebgstr = "ac_pjlx_tap1_reward_two.png"
                refreshBg = LuaCCScale9Sprite:createWithSpriteFrameName(titlebgstr,CCRect(92, 14, 1, 1),touchLuaSpr)
                refreshBg:setContentSize(CCSizeMake(400, 28))
            elseif idx == 2 then
                titlebgstr = "ac_pjlx_tap1_reward_three.png"
                refreshBg = LuaCCScale9Sprite:createWithSpriteFrameName(titlebgstr,CCRect(32, 14, 1, 1),touchLuaSpr)
                refreshBg:setContentSize(CCSizeMake(250, 28))
            else 
                refreshBg = LuaCCScale9Sprite:createWithSpriteFrameName(titlebgstr,CCRect(32, 14, 1, 1),touchLuaSpr)
                refreshBg:setContentSize(CCSizeMake(250, 28))
            end
            refreshBg:setPosition(ccp(265, cellHeight - 25))
            backBg:addChild(refreshBg)
            local numstr = 1
            if cfg.pRankList1[self.rewardIndex][idx+1].rank[1] == cfg.pRankList1[self.rewardIndex][idx+1].rank[2] then
                numstr = cfg.pRankList1[self.rewardIndex][idx+1].rank[1]

            else
                numstr = cfg.pRankList1[self.rewardIndex][idx+1].rank[1].."-"..cfg.pRankList1[self.rewardIndex][idx+1].rank[2]
            end
            G_addWrapLb(refreshBg, ccp(refreshBg:getContentSize().width /2, 16), getlocal("ac_pjlx_psenore_title_1", {numstr}), G_getLS(20, 18), 220, {anchorCcp=ccp(0.5, 0.5), lbType="center"})

            local rd = FormatItem(cfg.pRankList1[self.rewardIndex][idx+1].r, nil, true)
            for i = 1, #rd do
                local icon,iconScale
                local function checkTvScroll()
                    if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                        return true
                    else
                        return false
                    end
                end

                icon,iconScale = G_getItemIcon(rd[i],80,true,self.layerNum,checkTvScroll)
                icon:setTouchPriority(-(self.layerNum-1)*20-2)
                icon:setAnchorPoint(ccp(0.5,0.5))
                icon:setPosition(ccp(70 + math.fmod(i-1, 4)*120, backBg:getContentSize().height - (math.floor((i-1)/4))*100 - 90))
                backBg:addChild(icon)
                local numLabel = GetTTFLabel("x"..FormatNumber(math.ceil(rd[i].num)), 20)
                numLabel:setAnchorPoint(ccp(1, 0))
                numLabel:setPosition(icon:getPositionX()+40-5, icon:getPositionY()-40+5)
                backBg:addChild(numLabel, 3)
    
                if rd[i].type == "p" then
                    G_showPropDetail2(rd[i].key,icon,nil,nil,self.layerNum,88,0)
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

function acPjlxRewardSmallDialog:addTabBtn()
    for i = 1, 3 do
        local tabBtn = CCMenu:create()
        local tabBtnItem
        tabBtnItem = CCMenuItemImage:create("ac_pjlx_reward_tabbtn.png", "ac_pjlx_reward_tabbtn.png","ac_pjlx_reward_tabbtnl.png")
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
            for k,v in pairs(self.allTabs) do
                if v:getTag() == self.tableIndex then
                   v:setEnabled(false)
                else
                   v:setEnabled(true)
                end
           end
        end
        tabBtnItem:registerScriptTapHandler(tabClick)
        local btnstr = "ac_pjlx_reward_tab_"..i
        local btnlb = G_addWrapLb(tabBtnItem, ccp(tabBtnItem:getContentSize().width /2, tabBtnItem:getContentSize().height /2), getlocal(btnstr), G_getLS(22, 18), tabBtnItem:getContentSize().width, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
        tabBtn:setPosition(25+(i-1) * 160, self.bgSize.height -110)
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

function acPjlxRewardSmallDialog:getCellheight(idx)
    local vo = acPjlxVoApi:getAcVo()
    local cfg = vo.acCfg
    local cellheight = 400
    if  self.tableIndex == 1 then
        if  idx == 0 then
            cellheight = math.ceil(#FormatItem(cfg.pool1, nil, true)/4) * 100 + 100
        else 
            cellheight = math.ceil(#FormatItem(cfg.pool2, nil, true)/4) * 100 + 100
        end
    elseif self.tableIndex == 2  then
        if  idx ~= nil then
            cellheight = math.ceil(#FormatItem(cfg.rankList1[self.rewardIndex][idx+1].r, nil, true)/4) * 100 + 50
        end
    elseif self.tableIndex == 3  then
        if  idx ~= nil then
            cellheight = math.ceil(#FormatItem(cfg.pRankList1[self.rewardIndex][idx+1].r, nil, true)/4) * 100 + 50
        end
    end 
    return cellheight
end

function acPjlxRewardSmallDialog:getCellNum(idx)
    local vo = acPjlxVoApi:getAcVo()
    local cfg = vo.acCfg
    local len 
    if  self.tableIndex == 1 then
        len  = 2
    elseif self.tableIndex == 2 then
        len = #cfg.rankList1[self.rewardIndex]
    elseif self.tableIndex == 3 then
        len = #cfg.pRankList1[self.rewardIndex]
    end
    return len
end

function acPjlxRewardSmallDialog:dispose()
    self.tableIndex = nil 
    for k,v in pairs(self.allTabs) do
        self.allTabs[k]=nil
    end
    self.allTabs=nil
    self.rewardIndex = nil
    if self.dialogLayer ~= nil  and tolua.cast(self.dialogLayer,"CCLayer") then
		self.dialogLayer:removeFromParentAndCleanup(true)
		self.dialogLayer=nil
	end
    G_rp("public/dockRefit/dockRefitImage2")
	self = nil
end