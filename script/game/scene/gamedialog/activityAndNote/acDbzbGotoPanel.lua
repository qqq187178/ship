

acDbzbGotoPanel = smallDialog:new()

function acDbzbGotoPanel:new(gotoFun, pid)
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	nc.dialogLayer = nil
    nc.gotoFun=gotoFun
    nc.pid=pid
	return nc
end

function acDbzbGotoPanel:init(layerNum)

    local vo=acDbzbVoApi:getAcVo()
    self.cfg=acDbzbVoApi:getAcCfg().propList[self.pid].getActiveId
    self.layerNum = layerNum
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png", CCRect(268, 50, 1, 1), function()end)
    self.dialogLayer = CCLayer:create()
    dialogBg:setTouchPriority(-(layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true);
    self.bgLayer = dialogBg
    self.bgSize = CCSizeMake(550, 100+#self.cfg*135)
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


    if self.cfg then
        local function tvCallBack(...)
            return self:eventHandler(...)
        end
        local hd = LuaEventHandler:createHandler(tvCallBack)
        self.tv = LuaCCTableView:createWithEventHandler(hd,CCSizeMake(540, self.bgSize.height-80),nil)
        self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
        self.tv:setPosition(ccp(6,20))
        self.bgLayer:addChild(self.tv,5)
    end
end

function acDbzbGotoPanel:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return #self.cfg
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(540, 130)
    elseif fn=="tableCellAtIndex" then

        local cell=CCTableViewCell:new()
        cell:autorelease()

        local type=self.cfg[idx+1]

        local function toGetfunc()
            if self.tv and self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                if type=="tjlb" then
                    self:close()
                    G_closeAllCommonDialog()
                    mainUiQuickBtn:showDailyHappy("tjlb")
                elseif type=="dbzb_1" then
                    self:close()
                    self.gotoFun(0)
                elseif type=="dbzb_2" then
                    self:close()
                    self.gotoFun(1)
                else
                    self:close()
                    self.gotoFun(2)
                end
            end
        end
      

        local bkg = LuaCCSprite:createWithSpriteFrameName("ac_dbzb_getBkg.png", toGetfunc)
        bkg:setPosition(ccp(270, 65))
        bkg:setAnchorPoint(ccp(0.5, 0.5))
        bkg:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
        cell:addChild(bkg, 2)
        local picname, title = self:getPicAndName(type)
        G_addSp(bkg, ccp(95, 65), picname, {anchorCcp=ccp(0.5,0.5)} )
        local namelb = G_addWrapLb(bkg, ccp(170, 65), getlocal(title), G_getLS(26,22), 200, {fColor=ccc3(244, 237, 154), lbType="left",anchorCcp=ccp(0,0.5)})

        G_addSp(bkg, ccp(500, 65), "ac_dbzb_gobtn.png", {anchorCcp=ccp(0.5,0.5)})
        local timestr = self:getAcTime(idx)
        local timelb = G_addWrapLb(bkg, ccp(170, 22), getlocal(timestr), G_getLS(22,18), 350, {lbType="left",anchorCcp=ccp(0,0.5)})   
        return cell
    elseif fn=="ccTouchBegan" then
        isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end

function acDbzbGotoPanel:getPicAndName(type)
    local picname, title
    if type=="tjlb" then
        picname = "ac_dbzb_goto_zbx.png"
        title = "activity_tjlb_title"
    elseif type=="dbzb_1" then
        picname = "ac_dbzb_goto_db.png"
        title = "activity_dbzb_tab1"
    elseif type=="dbzb_2" then
        picname = "ac_dbzb_goto_jx.png"
        title = "activity_dbzb_tab2"
    else
        picname = "ac_dbzb_goto_jx.png"
        title = "activity_dbzb_tab3"
    end

    return picname, title
end

function acDbzbGotoPanel:getAcTime(idx)
    local acVo = activityVoApi:getActivityVo("dbzb")
    if acVo == nil then
        return getlocal("not_open")
    else
        return activityVoApi:getActivityTimeStr(acVo.st,acVo.acEt)
    end
end

function acDbzbGotoPanel:dispose()
    if self.dialogLayer ~= nil  and tolua.cast(self.dialogLayer,"CCLayer") then
		self.dialogLayer:removeFromParentAndCleanup(true)
		self.dialogLayer=nil
	end
    self.tv = nil
	self = nil
end