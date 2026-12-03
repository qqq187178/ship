acHhzfFighRankSD = smallDialog:new()

function acHhzfFighRankSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    nc.dialogLayer = nil
    self.allTabs = {}

    self.thisW=560
    self.thisH=760
    return nc
end

function acHhzfFighRankSD:dispose()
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

function acHhzfFighRankSD:init(layerNum, ranks)
    self.ranks = ranks[2]
    self.layerNum = layerNum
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
    local titleLb = GetTTFLabel(getlocal("ac_hhzf_fight_rank_tab2"), 24)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(titleLb)
    titleLb:setPosition(ccp(self.bgLayer:getContentSize().width / 2, self.bgLayer:getContentSize().height - 25))

    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(tvCallBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.thisW, 580-25),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    self.tv:setPosition(ccp(0,100))
    self.bgLayer:addChild(self.tv,5)

    local topBkg = G_addScale9Sp(self.bgLayer, ccp(self.thisW*0.5, self.thisH-60), "ac_hhzf_content_bkg.png", CCRect(10, 10, 1, 1), CCSizeMake(self.thisW-20, 35), {anchorCcp=ccp(0.5,1), childNum=1})
    G_addLb(topBkg, ccp(50, G_getH(topBkg)*0.5), getlocal("alliance_scene_rank"), 20, {anchorCcp=ccp(0.5, 0.5)}) 
    G_addLb(topBkg, ccp(250, G_getH(topBkg)*0.5), getlocal("ac_hhzf_fight_rank_lb1"), 20, {anchorCcp=ccp(0.5, 0.5)}) 
    G_addLb(topBkg, ccp(420, G_getH(topBkg)*0.5), getlocal("ac_hhzf_fight_rank_lb2"), 20, {anchorCcp=ccp(0.5, 0.5)}) 

    -- G_addWrapLb(self.bgLayer, ccp(self.thisW*0.5, 50), getlocal("ac_hhzf_rank_desc",{99999}), 20, self.thisW-10, {anchorCcp=ccp(0.5, 0.5), lbType="center",fColor = G_ColorEquipOrange})


    local myScore = 0
    local myRank = -1
    for k,v in pairs(self.ranks) do
        if tonumber(v[2])==tonumber(playerVoApi:getUid()) then
            myScore = v[7]
            myRank = k
        end
    end
    local myBkg=G_addScale9Sp(self.bgLayer, ccp(self.thisW/2, 20), "newUI_bkg3.png", CCRect(14,14,1,1), CCSizeMake(self.thisW-10, 80), {anchorCcp=ccp(0.5, 0), childNum=1})
    G_addLb(myBkg,ccp(30, G_getH(myBkg)*0.5+5),getlocal("ac_hhzf_fight_rank_lb3", {G_formatActiveDate(myScore)}),20, {anchorCcp=ccp(0,0)})
    G_addLb(myBkg,ccp(30, G_getH(myBkg)*0.5-5),getlocal("ac_hhzf_fight_rank_lb4", {myRank==-1 and getlocal("dimensionalWar_out_of_rank") or myRank}),20, {anchorCcp=ccp(0,1)})
    G_addSp(myBkg,ccp(self.thisW-36,G_getH(myBkg)*0.5),"common_btn_reward.png",{callFun = function()
        require "luascript/script/game/scene/gamedialog/activityAndNote/acHhzfRankSD"
        local sDialog = acHhzfRankSD:new()
        sDialog:init(self.layerNum + 1)
    end,layerNum = self.layerNum ,anchorCcp=ccp(1,0.5),  touchNum=5})
end

function acHhzfFighRankSD:eventHandler(handler,fn,idx,cel)
    local ch = 110
    if fn=="numberOfCellsInTableView" then
        return #self.ranks
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(self.thisW, ch)
    elseif fn=="tableCellAtIndex" then

        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cfg = acHhzfVoApi:getCfg().occupyRank[idx+1]
        local info = self.ranks[idx+1]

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
            G_addLb(ranksmall, ccp(G_getW(ranksmall)*0.5, G_getH(ranksmall)*0.5 - 4), info[1], 24, {anchorCcp=ccp(0.5, 0.5)})
        end

        local params = {}
        params.posX = 100
        params.posY = ch - (ch-80)*0.5
        params.headWidth = 80
        params.parent = cell
        params.pic = info[4]
        params.add = info[5] or ""
        params.border = info[6] or ""
        local photoBgSp = G_addPhotoCommon(params)

        G_addLb(cell, ccp(268, ch*0.5), "S"..info[1].." "..info[3], 20, {anchorCcp=ccp(0.5, 0.5), fColor=G_ColorEquipBlue})
        G_addLb(cell, ccp(430, ch*0.5), G_formatActiveDate(info[7]), 20, {anchorCcp=ccp(0.5, 0.5)})

        
        return cell
    elseif fn=="ccTouchBegan" then
        isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end


