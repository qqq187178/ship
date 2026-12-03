aiTroopsJBInfoDialog = smallDialog:new()
function aiTroopsJBInfoDialog:new()

    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.thisW = G_SW - 40
    nc.thisH = 550
    

    return nc
end

function aiTroopsJBInfoDialog:init(layerNum, desc3Tb)
    
    self.layerNum = layerNum
    self.desc3Tb=desc3Tb

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 10)
    self.dialogLayer:setBSwallowsTouches(true)
    
    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_smallBg.png", CCRect(134, 100, 2, 1), function()end)
    self.bgLayer:setContentSize(CCSizeMake(self.thisW, self.thisH))
    self.bgLayer:setTouchPriority((-(self.layerNum - 1) * 20 - 12))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    touchDialogBg:setTouchPriority(-(self.layerNum - 1) * 20 - 13)
    touchDialogBg:setContentSize(CCSizeMake(G_SW, G_SH))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1)
    
    local titleLb = GetTTFLabel(getlocal("aiTroops_lb28"), 23)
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
    closeBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 19)
    closeBtn:setPosition(0, 0)
    self.bgLayer:addChild(closeBtn)
    
    self:initTableView()
    
    sceneGame:addChild(self.dialogLayer, self.layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    
    self:show()
end

--设置对话框里的tableView
function aiTroopsJBInfoDialog:initTableView()
    self.tvW=self.thisW
    self.tvH=self.thisH-50
    self.tvLen=1
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,20), nil, CCSizeMake(self.tvW, self.tvH-25), callFun, callFun2, self.tvH, self.tvLen)
end

function aiTroopsJBInfoDialog:tvHandler(cell,idx,cellH)
    local sy=cellH-30
    G_addLb(cell, ccp(10, sy), getlocal("aiTroops_lb35"), 25, {anchorCcp=ccp(0,0)})
    for k,v in pairs(self.desc3Tb) do
        sy=sy-80
        G_addWrapLb(cell, ccp(10, sy), v, 20, self.tvW-20, {fColor=G_ColorAiTb[k+1], anchorCcp=ccp(0,0.5)})
    end
end

function aiTroopsJBInfoDialog:dispose()
    self.thisW = nil
    self.thisH = nil
end
