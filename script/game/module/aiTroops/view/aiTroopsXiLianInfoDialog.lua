aiTroopsXiLianInfoDialog = smallDialog:new()
function aiTroopsXiLianInfoDialog:new()

    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.thisW = 600
    nc.thisH = 600
    

    return nc
end

function aiTroopsXiLianInfoDialog:init(layerNum, aiVo)
    
    self.layerNum = layerNum
    self.aiVo=aiVo

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.dialogLayer:setBSwallowsTouches(true)
    
    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_smallBg.png", CCRect(134, 100, 2, 1), function()end)
    self.bgLayer:setContentSize(CCSizeMake(self.thisW, self.thisH))
    self.bgLayer:setTouchPriority((-(self.layerNum - 1) * 20 - 2))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    touchDialogBg:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
    touchDialogBg:setContentSize(CCSizeMake(G_SW, G_SH))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1)
    
    local titleLb = GetTTFLabel(getlocal("aiTroops_lb28"), 23)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(self.thisW / 2, self.thisH - 25)
    titleLb:setColor(G_ColorGreen)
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
    
    sceneGame:addChild(self.dialogLayer, self.layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    
    self:show()
end

--设置对话框里的tableView
function aiTroopsXiLianInfoDialog:initTableView()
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

function aiTroopsXiLianInfoDialog:tvHandler(cell,idx,cellH)
    local sy=cellH-30
    G_addSp(cell, ccp(self.tvW*0.5,sy), "ac_common_titleBkg.png", {anchorCcp=ccp(0.5,0.5)})
    G_addLb(cell, ccp(self.tvW*0.5, sy), getlocal("aiTroops_lb29"), 25, {anchorCcp=ccp(0.5,0.5)})
    sy=sy-40
    local colorTb={G_ColorEquipBlue, G_ColorEquipPurple, G_ColorEquipOrange, G_PropertyColor22}
    local tb=aiTroopsCfg.xilianTips1
    for k,v in pairs(tb) do
        local colorStr=getlocal("serverCompetition_ship_color_"..v.quality)
        local lb=G_addWrapLb(cell, ccp(30, sy), getlocal("aiTroops_lb36", {colorStr, v.range[1], v.range[2]}), 22, self.thisW-50, {fColor=colorTb[k], anchorCcp=ccp(0,1)})
        sy=sy-G_getH(lb)-2
    end

    sy=sy-30
    G_addSp(cell, ccp(self.tvW*0.5,sy), "ac_common_titleBkg.png", {anchorCcp=ccp(0.5,0.5)})
    G_addLb(cell, ccp(self.tvW*0.5, sy), getlocal("aiTroops_lb30"), 25, {anchorCcp=ccp(0.5,0.5)})
    sy=sy-40
    local showStr=""
    for i=1,5 do
        showStr=showStr..getlocal("aiTroops_xl_info"..i).."\n"
    end

    G_addLabelView(cell, self.layerNum, ccp(30, 10), CCSizeMake(self.thisW-60, sy-10), showStr, {22, lbType="left",fColor=G_ColorGreen, childNum=3, verticalTextAlignment=kCCVerticalTextAlignmentTop})
end

function aiTroopsXiLianInfoDialog:dispose()
    self.thisW = nil
    self.thisH = nil
end
