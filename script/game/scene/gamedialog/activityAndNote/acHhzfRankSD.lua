acHhzfRankSD = smallDialog:new()

function acHhzfRankSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	nc.dialogLayer = nil
    self.allTabs = {}

    self.thisW=560
    self.thisH=760
	return nc
end

function acHhzfRankSD:dispose()
    self.tableIndex = nil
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

function acHhzfRankSD:init(layerNum)
    self.layerNum = layerNum
    self.tableIndex = 1
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png", CCRect(268, 50, 1, 1), function()end)
    self.dialogLayer = CCLayer:create()
    dialogBg:setTouchPriority(-(layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true);
    self.bgLayer = dialogBg
    self.bgSize = CCSizeMake(self.thisW, self.thisH)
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
    local titleLb = GetTTFLabel(getlocal("ac_yrj_lb_poolTitle"), 24)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(titleLb)
    titleLb:setPosition(ccp(self.bgLayer:getContentSize().width / 2, self.bgLayer:getContentSize().height - 25))
    self:addTabBtn()

    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(tvCallBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.thisW, 580),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    self.tv:setPosition(ccp(0,25))
    self.bgLayer:addChild(self.tv,5)


    local topBkg = G_addScale9Sp(self.bgLayer, ccp(self.thisW*0.5, self.thisH-110), "ac_hhzf_content_bkg.png", CCRect(10, 10, 1, 1), CCSizeMake(self.thisW-20, 35), {anchorCcp=ccp(0.5,1), childNum=1})
    G_addLb(topBkg, ccp(50, G_getH(topBkg)*0.5), getlocal("alliance_scene_rank"), 20, {anchorCcp=ccp(0.5, 0.5)}) 
    G_addLb(topBkg, ccp(280, G_getH(topBkg)*0.5), getlocal("award"), 20, {anchorCcp=ccp(0.5, 0.5)}) 

    G_addScale9Sp(self.bgLayer, ccp(0,self.thisH), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0,0), childNum=100, layerNum=layerNum, callFun=touchLuaSpr, touchNum=10, opacity=1} )
    G_addScale9Sp(self.bgLayer, ccp(0,0), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0,1), childNum=100, layerNum=layerNum, callFun=touchLuaSpr, touchNum=10, opacity=1} )
end

function acHhzfRankSD:eventHandler(handler,fn,idx,cel)
    local cfg = acHhzfVoApi:getCfg()
    if fn=="numberOfCellsInTableView" then
        if self.tableIndex==1 then
            return #cfg.collectionRank
        else
            return #cfg.occupyRank
        end
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.thisW, 110)
    elseif fn=="tableCellAtIndex" then

        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cfg = acHhzfVoApi:getCfg().collectionRank[idx+1]
        if self.tableIndex == 2 then
            cfg = acHhzfVoApi:getCfg().occupyRank[idx+1]
        end
        local rdTb = FormatItem(cfg.r, true, true)

        local rankbgstr = "ac_hhzf_rank_bkg"..(idx+1)..".png"
        local rankIconStr = "common_rank"..(idx+1).."Icon.png"
        if idx >= 3 then
            rankbgstr = "ac_hhzf_rank_bkg4.png"
            rankIconStr = "common_rank4Icon.png"
        end
        local backBg = G_addSp(cell, ccp(10, 110), rankbgstr, {anchorCcp=ccp(0, 1)})
        backBg:setScaleX(0.88)
        local ranksmall = G_addSp(cell, ccp(20, 55), rankIconStr, {anchorCcp=ccp(0, 0.5)})
        if idx>=3 then
            ranksmall:setPositionX(35)
            G_addLb(ranksmall, ccp(G_getW(ranksmall)*0.5, G_getH(ranksmall)*0.5 - 4), cfg.t[1].."-"..cfg.t[2], 24, {anchorCcp=ccp(0.5, 0.5)})
        end

        local function eventHandler(handler,fn,index,cel)
            if fn=="numberOfCellsInTableView" then     
                return #rdTb
            elseif fn=="tableCellSizeForIndex" then
                local tmpSize
                tmpSize=CCSizeMake(80,80)
                return  tmpSize
            elseif fn=="tableCellAtIndex" then
                local cell2=CCTableViewCell:new()
                cell2:autorelease()
                G_addItem(cell2, self.layerNum, ccp(0,40), 70, rdTb[index+1], {anchorCcp=ccp(0,0.5), touchNum=3, isShowNum=true})
                return cell2
            elseif fn=="ccTouchBegan" then
                isTvMoved=false
                return true
            elseif fn=="ccTouchMoved" then
                isTvMoved=true
            elseif fn=="ccTouchEnded"  then
               
            end
        end
        local function callback( ... )
            return eventHandler(...)
        end
        local hd=LuaEventHandler:createHandler(callback)
        local rewardTv=LuaCCTableView:createHorizontalWithEventHandler(hd,CCSizeMake(80*5,80),nil)
        rewardTv:setPosition(ccp(120,12))
        if #rdTb>5 then
            rewardTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
            rewardTv:setMaxDisToBottomOrTop(120)
        end
        cell:addChild(rewardTv,2)
        return cell
    elseif fn=="ccTouchBegan" then
        isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end


function acHhzfRankSD:addTabBtn()
    for i = 1, 2 do
        local tabBtn = CCMenu:create()
        local tabBtnItem
        tabBtnItem = CCMenuItemImage:create("ac_hhzf_tab2.png", "ac_hhzf_tab1.png","ac_hhzf_tab1.png")
        tabBtnItem:setPosition(0,0)
        tabBtnItem:setScale(0.9)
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
        local btnstr = "ac_hhzf_rank_tab"..i
        local btnlb = G_addWrapLb(tabBtnItem, ccp(tabBtnItem:getContentSize().width /2, tabBtnItem:getContentSize().height /2), getlocal(btnstr), G_getLS(22, 18), tabBtnItem:getContentSize().width, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
        tabBtn:setPosition(10+(i-1) * 270, self.bgSize.height -110)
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

function acHhzfRankSD:updataUI()
end


