
--  守卫商店 货币获取途径
acSwsdCoinGetSmallDialog = smallDialog:new()

function acSwsdCoinGetSmallDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	nc.dialogLayer = nil
	return nc
end

function acSwsdCoinGetSmallDialog:init(layerNum)
    self.layerNum = layerNum
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png", CCRect(268, 50, 1, 1), function()end)
    self.dialogLayer = CCLayer:create()
    dialogBg:setTouchPriority(-(layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true);
    self.bgLayer = dialogBg
    self.bgSize = CCSizeMake(540, 750)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    
    -- 背景遮罩
    local function touchLuaSpr()
        self:close()
    end

    local topBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr)
	topBg:setTouchPriority(-(layerNum-1)*20-6)
	local rect=CCSizeMake(G_VisibleSizeWidth,120)
	topBg:setContentSize(rect)
	topBg:setOpacity(0)
	topBg:setPosition(ccp(G_VisibleSizeWidth /2 - 40 ,G_VisibleSizeHeight - 330))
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
    local titleLb = GetTTFLabel(getlocal("ac_ann6_toget_title"), 24)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(titleLb)
    titleLb:setPosition(ccp(self.bgLayer:getContentSize().width / 2, self.bgLayer:getContentSize().height - 25))

    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(tvCallBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd,CCSizeMake(540, 670),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(ccp(0,20))
    self.bgLayer:addChild(self.tv,5)
end

function acSwsdCoinGetSmallDialog:eventHandler(handler,fn,idx,cel)
    local vo=acWxtmVoApi:getAcVo()
    local cfg = vo.acCfg
    if fn=="numberOfCellsInTableView" then
        return #cfg.getActive
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(540, 130)
    elseif fn=="tableCellAtIndex" then

        local cell=CCTableViewCell:new()
        cell:autorelease()
        local function toGetfunc()
            if self.tv and self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                local acVo 
                local key = cfg.getActive[idx +1]
                if key == "wxtm" or key == "tjlb" then
                    acVo = activityVoApi:getActivityVo("wxtm")
                else
                    acVo = activityVoApi:getActivityVo(key)
                end
                if acVo and acVo.acCfg then
                    if acVo.acCfg.levelLimit and (acVo.acCfg.levelLimit and playerVoApi:getPlayerLevel() < acVo.acCfg.levelLimit) then
                        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("local_war_level_limit", {acVo.acCfg.levelLimit}), 30)
                        do return end
                    end
                end
                if acVo == nil or activityVoApi:isStart(acVo) == false then
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("backstage180"), 28)
                    return
                end
                if key == "tjlb" then
                    self:close()
                    G_closeAllCommonDialog()
                    mainUiQuickBtn:showDailyHappy("tjlb")
                elseif key == "zzjx2" then
                    self:close()
                    acZzjx2VoApi:showDialog(self.layerNum + 1)
                elseif key == "qghd" then
                    self:close()
                    G_closeAllCommonDialog()
                    acQghdVoApi:showMainDialog(self.layerNum + 1)
                elseif key == "bbw" then
                    self:close()
                    acBbwVoApi:showCommonDialog(self.layerNum + 1)
                elseif key == "wxtm" then
                    self:close()
                    acWxtmDialog:showDialog(self.layerNum + 1)
                elseif key == "activeTask" then
                    self:close()
                    acActiveTaskVoApi:showDialog(self.layerNum + 1)
                elseif key == "hby" then
                    self:close()
                    G_closeAllCommonDialog()
                    acHbyVoApi:showMainDialog(self.layerNum + 1)
                elseif key == "wwyf" then
                    self:close()
                    activityVoApi:showWwyfDialog(self.layerNum + 1)
                end
            end
        end
      

        local bkg = LuaCCSprite:createWithSpriteFrameName("ac_wxtm_get_cell.png", toGetfunc)
        bkg:setPosition(ccp(270, 65))
        bkg:setAnchorPoint(ccp(0.5, 0.5))
        bkg:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
        cell:addChild(bkg, 2)
        local picname, title = self:getPicAndName(cfg.getActive[idx +1])
        G_addSp(bkg, ccp(95, 55), picname, {anchorCcp=ccp(0.5,0.5)} )
        local namelb = G_addWrapLb(bkg, ccp(170, 60), getlocal(title), G_getLS(26,22), 200, {fColor=ccc3(244, 237, 154), lbType="left",anchorCcp=ccp(0,0.5)})

        G_addSp(bkg, ccp(500, 60), "ac_wxtm_get_gobtn.png", {anchorCcp=ccp(0.5,0.5)})
        local timestr = self:getAcTime(cfg.getActive[idx +1])
        local timelb = G_addWrapLb(bkg, ccp(170, 20), getlocal(timestr), G_getLS(22,18), 350, {lbType="left",anchorCcp=ccp(0,0.5)})   
        return cell
    elseif fn=="ccTouchBegan" then
        isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end

function acSwsdCoinGetSmallDialog:getPicAndName(key)
    local picname, title
    if key == "tjlb" then
        picname = "ac_ann6_zbx.png"
        title = "activity_tjlb_title"
    elseif key == "zzjx2" then
        picname = "ac_ann6_zzjx.png"
        title = "activity_zzjx2_title_v9"
    elseif key == "qghd" then
        picname = "ac_ann6_qsg.png"
        title = "ac_qghd_title"
    elseif key == "bbw" then
        picname = "ac_ann6_bbw.png"
        title = "ac_bbw_title"
    elseif key == "wxtm" then
        picname = "ac_ann6_lxtm.png"
        title = "activity_wxtm_title"
    elseif key == "activeTask" then
        picname = "ac_ann6_hyrw.png"
        title = "ac_activeTask_title"
    elseif key == "hby" then
        picname = "ac_ann6_hby.png"
        title = "ac_hby_title"
    elseif key == "wwyf" then
        picname = "ac_ann6_wwyf.png" 
        title = "activity_wwyf_title"
    end
    return picname, title
end

function acSwsdCoinGetSmallDialog:getAcTime(key)
    local acVo
    if key == "wxtm" or key == "tjlb" then
        acVo = activityVoApi:getActivityVo("wxtm")
    else
        acVo = activityVoApi:getActivityVo(key)
    end
    if acVo == nil then
        return getlocal("not_open")
    else
        return activityVoApi:getActivityTimeStr(acVo.st,acVo.acEt)
    end
end

function acSwsdCoinGetSmallDialog:dispose()
    if self.dialogLayer ~= nil  and tolua.cast(self.dialogLayer,"CCLayer") then
		self.dialogLayer:removeFromParentAndCleanup(true)
		self.dialogLayer=nil
	end
    self.tv = nil
	self = nil
end