--AI部队，生产部队页签，生产解锁的小弹窗
aiTroopsQiangDuDialog= smallDialog:new()

function aiTroopsQiangDuDialog:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    nc.thisW = 640
    nc.thisH = 800
    return nc
end 

function aiTroopsQiangDuDialog:init(layerNum, callFun)
    self.layerNum = layerNum+1
    self.callFun=callFun

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.dialogLayer:setBSwallowsTouches(true)
    
    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_smallBg.png", CCRect(134, 100, 2, 1), function()end)
    self.bgLayer:setContentSize(CCSizeMake(self.thisW, self.thisH))
    self.bgLayer:setTouchPriority((-(self.layerNum - 1) * 20 - 2))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)
    
    local titleLb = GetTTFLabel(getlocal("aiTroops_lb81"), 25)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(self.thisW / 2, self.thisH - 25)
    titleLb:setColor(G_mainTitleColor)
    self.bgLayer:addChild(titleLb, 2)

    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    
    local closeBtnItem = GetButtonItem("ac_common_close.png", "ac_common_close_down.png", "ac_common_close_down.png", close)
    closeBtnItem:setAnchorPoint(ccp(1, 1))
    closeBtnItem:setPosition(self.thisW - 3, self.thisH+2)


    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    -- closeBtn:addChild(closeBtnItem)
    closeBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 9)
    closeBtn:setPosition(0, 0)
    self.bgLayer:addChild(closeBtn)
    
    self:initTableView()

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    touchDialogBg:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1)
    
    sceneGame:addChild(self.dialogLayer, self.layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    
    self:show()
end

function aiTroopsQiangDuDialog:initTableView()
    G_addLb(self.bgLayer, ccp(10, self.thisH-55), getlocal("aiTroops_lb82",{aiTroopsVoApi:getAllQd()}), G_getLS(22,20), {fColor=G_ColorBlue,anchorCcp=ccp(0,1)})

    self.tvW=self.thisW
    self.tvH=self.thisH-100
    self.tvLen=#aiTroopsCfg.shipUnlock
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,0), nil, CCSizeMake(self.tvW, self.tvH), callFun, callFun2, 135, self.tvLen)
end

function aiTroopsQiangDuDialog:tvHandler(cell,idx,cellH)
    local ixs=self.tvLen-idx
    local cfg=aiTroopsCfg.shipUnlock[ixs]
    local totalQD=aiTroopsVoApi:getAllQd()

    local bkg=G_addScale9Sp(cell, ccp(10, 5), "ai_bkg4.png", CCRect(16,60,1,1), CCSizeMake(self.tvW-20,cellH-5), {anchorCcp=ccp(0,0)} )
    local bkgW=G_getW(bkg)
    local bkgH=G_getH(bkg)

    local function showRewardFun(a,b,tag)
        print("tag....", tag)
        local cfg=aiTroopsCfg.shipGroup[tag]
        local getExp=cfg.r.at[1].exp
        rdTb=aiTroopsCfg[cfg.pool][1].reward
        
        local award = FormatItem(rdTb,nil,true)
        local sd=aiShowRewardDialog:new()
        sd:init(self.layerNum+1,award,getlocal("aiTroops_lb45", {getExp}))
    end
    G_addSp(bkg, ccp(0,bkgH*0.5), "ai_box"..cfg.quality..".png", {scale=0.8, anchorCcp=ccp(0,0.5), layerNum=self.layerNum, callFun=showRewardFun, tag=cfg.groupIndex})

    local cIdx=cfg.quality+4
    local colorStr=getlocal(cIdx<5 and "serverCompetition_ship_color_"..cIdx or "alienArms_shipColor"..cIdx)
    local fColor=totalQD>=cfg.unlockQd and G_ColorAiTb[cfg.quality+4] or ccc3(120,120,120)
    G_addWrapLb(bkg, ccp(120, 95), getlocal("aiTroops_lb83", {colorStr}), G_getLS(20,16), 500, {fColor=fColor, anchorCcp=ccp(0,0.5)})
    G_addWrapLb(bkg, ccp(120, 35), ixs==1 and getlocal("aiTroops_lb94") or getlocal("aiTroops_lb84", {cfg.unlockQd}), G_getLS(20,16), 500, {anchorCcp=ccp(0,0.5)})

    local saveIdx=G_getCache("aiTroopsRed") or 0
    if saveIdx=="" then
        saveIdx=0
    end
    if totalQD>=cfg.unlockQd and cfg.quality>tonumber(saveIdx) then
        G_setCache("aiTroopsRed", tostring(cfg.quality))
    end
    return cell
end

function aiTroopsQiangDuDialog:dispose()
    if self.callFun then
        self:callFun()
    end
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
