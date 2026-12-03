--营救行动奖励预览小弹板 （已用）
acYjxdRewardSmallDialog = smallDialog:new()

function acYjxdRewardSmallDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	nc.dialogLayer = nil
    self.allTabs = {}
	return nc
end

function acYjxdRewardSmallDialog:init(layerNum, rewardIndex)
    self.layerNum = layerNum
    self.rewardIndex = rewardIndex
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png", CCRect(268, 50, 1, 1), function()end)
    self.dialogLayer = CCLayer:create()
    dialogBg:setTouchPriority(-(layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true);
    self.bgLayer = dialogBg
    self.bgSize = CCSizeMake(550, 550)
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
	topBg:setContentSize(rect)
	topBg:setOpacity(0)
	topBg:setPosition(ccp(G_VisibleSizeWidth /2 - 60 ,G_VisibleSizeHeight - 400))
	dialogBg:addChild(topBg)

    local bottomBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr)
	bottomBg:setTouchPriority(-(self.layerNum-1)*20-6)
	local rect=CCSizeMake(G_VisibleSizeWidth,420)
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
    local titleLb = GetTTFLabel(getlocal("ac_yjxd_reward_title"), 24)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(titleLb)
    titleLb:setPosition(ccp(self.bgLayer:getContentSize().width / 2, self.bgLayer:getContentSize().height - 25))

    local vo=acYjxdVoApi:getAcVo()

    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(tvCallBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd,CCSizeMake(540, 480),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(5,20))
    self.bgLayer:addChild(self.tv,5)

end

function acYjxdRewardSmallDialog:eventHandler(handler,fn,idx,cel)
    local vo = acYjxdVoApi:getAcVo()
    local cfg = vo.acCfg
    if fn=="numberOfCellsInTableView" then
        return #cfg.rankList[self.rewardIndex]
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(540, 95)
    elseif fn=="tableCellAtIndex" then

        local cell=CCTableViewCell:new()
        cell:autorelease()
        local bgstr = "ac_yjxd_rank_"..(idx+1)..".png"
        if idx >= 3 then
            bgstr = "ac_yjxd_rank_4.png"
        end
        local bkg
        if idx < 3 then 
            bkg =  G_addSp(cell, ccp(270, 47), bgstr, {anchorCcp=ccp(0.5, 0.5)})
        else 
            bkg = LuaCCScale9Sprite:createWithSpriteFrameName(bgstr, CCRect(14, 14, 1, 1),function()end)
            bkg:setPosition(ccp(270, 47))
            bkg:setContentSize(CCSize(538, 89))
            cell:addChild(bkg)
        end
        if idx == 0 or idx == 1 or idx ==2 then
            local rank = idx +1
            local rankicon = "ac_yjxd_rank_icon"..rank..".png"
            local icom = G_addSp(bkg, ccp(20, 45), rankicon, {anchorCcp=ccp(0, 0.5)})
            -- if idx == 2 or idx == 1 then
            --     local Numstr = cfg.rankList[self.rewardIndex][idx +1].rank[1].."-"..cfg.rankList[self.rewardIndex][idx +1].rank[2]
            --     if cfg.rankList[self.rewardIndex][idx +1].rank[1] == cfg.rankList[self.rewardIndex][idx +1].rank[2] then
            --         Numstr = cfg.rankList[self.rewardIndex][idx +1].rank[1]
            --     end
            -- G_addWrapLb(icom, ccp(icom:getContentSize().width/2, icom:getContentSize().height/2 - 30), getlocal(Numstr), 20, 0, {anchorCcp=ccp(0.5, 0.5), lbType="center"})


            --end
        else
            local ranksmall = G_addSp(bkg, ccp(35, 45), "ac_yjxd_rank_icon4.png", {anchorCcp=ccp(0, 0.5)})
            local Numstr = cfg.rankList[self.rewardIndex][idx +1].rank[1].."-"..cfg.rankList[self.rewardIndex][idx +1].rank[2]
            if cfg.rankList[self.rewardIndex][idx +1].rank[2] ==  99999 then
                Numstr = cfg.rankList[self.rewardIndex][idx +1].rank[1].."+"
            end
            if cfg.rankList[self.rewardIndex][idx +1].rank[1] == cfg.rankList[self.rewardIndex][idx +1].rank[2] then
                Numstr = cfg.rankList[self.rewardIndex][idx +1].rank[1]
            end
            G_addWrapLb(ranksmall, ccp(ranksmall:getContentSize().width/2, ranksmall:getContentSize().height/2 - 30), getlocal(Numstr), 20, 0, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
        end 

        local rd = FormatItem(cfg.rankList[self.rewardIndex][idx +1].r, nil, true)
        local itemW1 = 70
        local midW1 = 10
        local sx = 180
        for k,v in pairs(rd) do
            local icon,iconScale
            local function checkTvScroll()
                if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                    return true
                else
                    return false
                end
            end
            icon,iconScale = G_getItemIcon(v,itemW1,true,self.layerNum,checkTvScroll)
            icon:setTouchPriority(-(self.layerNum-1)*20-2)
            icon:setAnchorPoint(ccp(0.5,0))
            icon:setPosition(ccp(sx+(k-1)*(itemW1+midW1),10))
            bkg:addChild(icon)
            local numLb=GetTTFLabel("x"..FormatNumber(v.num),22/iconScale)
            numLb:setAnchorPoint(ccp(1,0))
            numLb:setTag(88)
            numLb:setPosition(icon:getContentSize().width-5,5)
            icon:addChild(numLb)
    
            if v.type == "p" then
                G_showPropDetail2(v.key,icon,nil,nil,self.layerNum,88,0)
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

function acYjxdRewardSmallDialog:dispose()
    self.rewardIndex = nil
    if self.dialogLayer ~= nil  and tolua.cast(self.dialogLayer,"CCLayer") then
		self.dialogLayer:removeFromParentAndCleanup(true)
		self.dialogLayer=nil
	end
	self = nil
end