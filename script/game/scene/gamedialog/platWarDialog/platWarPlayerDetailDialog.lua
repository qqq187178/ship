platWarPlayerDetailDialog = smallDialog:new()

function platWarPlayerDetailDialog:new(data)
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    self.dialogWidth = 500
    self.dialogHeight = 450
    
    self.data = data
    return nc
end

function platWarPlayerDetailDialog:init(layerNum)
    self.isTouch = nil
    self.layerNum = layerNum
    
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png", CCRect(134, 100, 2, 1), function()end)
    self.dialogLayer = CCLayer:create()
    self.bgLayer = dialogBg
    self.bgSize = CCSizeMake(self.dialogWidth, self.dialogHeight)
    self.bgLayer:setContentSize(self.bgSize)
    self.dialogLayer:addChild(self.bgLayer, 1)
    self.dialogLayer:setTouchPriority(-(layerNum - 1) * 20 - 1)
    self.dialogLayer:setBSwallowsTouches(true)
    local function close()
        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("aD_close.png", "aD_closeDown.png", "aD_closeDown.png", close, nil, nil, nil)
    closeBtnItem:setPosition(0, 0)
    closeBtnItem:setAnchorPoint(CCPointMake(0, 0))
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum - 1) * 20 - 6)
    self.closeBtn:setPosition(ccp(self.dialogWidth - closeBtnItem:getContentSize().width, self.dialogHeight - closeBtnItem:getContentSize().height))
    dialogBg:addChild(self.closeBtn)
    
	local fontSize = G_getLS(24, 20)

    local titleLb = GetTTFLabel(getlocal("playerInfo"), fontSize)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(self.dialogWidth / 2, self.dialogHeight - 24)
    dialogBg:addChild(titleLb, 1)
    
    local params = {}
    params.posX = 35
    params.posY = dialogBg:getContentSize().height - 85
    params.headWidth = 100
    params.parent = dialogBg
    params.pic = self.data.pic
    params.border = self.data.bpic == nil and "" or self.data.bpic
    params.add = self.data.apic == nil and "" or self.data.apic
    G_addPhotoCommon(params)
    
    local nameLb = GetTTFLabel(self.data.name, 30)
    nameLb:setAnchorPoint(ccp(0, 1))
    nameLb:setPosition(params.posX + params.headWidth + 25, params.posY)
    nameLb:setColor(G_ColorGreen)
    self.bgLayer:addChild(nameLb)
    
    local fontColor = G_ColorGreen
    
    local rank = tonumber(self.data.rank)
    if rank == nil or rank == 0 then
        rank = 1
    end
    local rankLb = GetTTFLabelWrap("Lv. "..self.data.level.." "..playerVoApi:getRankName(rank), fontSize, CCSizeMake(300, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentBottom)
    rankLb:setAnchorPoint(ccp(0, 0))
    rankLb:setPosition(nameLb:getPositionX(), params.posY - params.headWidth)
    self.bgLayer:addChild(rankLb)
    
    self.blackBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), function()end)
    self.blackBg:setContentSize(CCSize(self.dialogWidth - 4, rankLb:getPositionY() - 35 - 10))
    self.blackBg:setAnchorPoint(ccp(0.5, 1))
    self.blackBg:setPosition(self.dialogWidth / 2, rankLb:getPositionY() - 35)
    self.bgLayer:addChild(self.blackBg)
    
    local platNameLb = GetTTFLabel(getlocal("platWar_name", {""}), fontSize)
    platNameLb:setAnchorPoint(ccp(0, 0))
    platNameLb:setPosition(params.posX, rankLb:getPositionY() - rankLb:getContentSize().height -55)
    platNameLb:setColor(fontColor)
    self.bgLayer:addChild(platNameLb)
    
    local valueLb = GetTTFLabel(platWarVoApi:getPlatNameStr(self.data.platId), fontSize)
    valueLb:setAnchorPoint(ccp(0, 0.5))
    valueLb:setPosition(platNameLb:getPositionX() + platNameLb:getContentSize().width, platNameLb:getPositionY() + platNameLb:getContentSize().height / 2)
    self.bgLayer:addChild(valueLb)
    
    local serverLb = GetTTFLabel(getlocal("serverWarLocal_server", {""}), fontSize)
    serverLb:setAnchorPoint(ccp(0, 0))
    serverLb:setPosition(platNameLb:getPositionX(), platNameLb:getPositionY() - platNameLb:getContentSize().height -15)
    serverLb:setColor(fontColor)
    self.bgLayer:addChild(serverLb)
    
    valueLb = GetTTFLabel(self.data.serverName, fontSize)
    valueLb:setAnchorPoint(ccp(0, 0.5))
    valueLb:setPosition(serverLb:getPositionX() + serverLb:getContentSize().width, serverLb:getPositionY() + serverLb:getContentSize().height / 2)
    self.bgLayer:addChild(valueLb)
    
    local powerLb = GetTTFLabel(getlocal("world_war_power", {""}), fontSize)
    powerLb:setAnchorPoint(ccp(0, 0))
    powerLb:setPosition(platNameLb:getPositionX(), serverLb:getPositionY() - serverLb:getContentSize().height -15)
    powerLb:setColor(fontColor)
    self.bgLayer:addChild(powerLb)
    
    valueLb = GetTTFLabel(FormatNumber(self.data.power), fontSize)
    valueLb:setAnchorPoint(ccp(0, 0.5))
    valueLb:setPosition(powerLb:getPositionX() + powerLb:getContentSize().width, powerLb:getPositionY() + powerLb:getContentSize().height / 2)
    self.bgLayer:addChild(valueLb)
    
    local allianceName
    if self.data.allianceName and self.data.allianceName ~= "" then
        allianceName = self.data.allianceName
    else
        allianceName = getlocal("alliance_info_content")
    end
    local allianceLb = GetTTFLabel(getlocal("local_war_history_alliance",{""}), fontSize)
    allianceLb:setAnchorPoint(ccp(0, 0))
    allianceLb:setPosition(platNameLb:getPositionX(), powerLb:getPositionY() - powerLb:getContentSize().height -15)
    allianceLb:setColor(fontColor)
    self.bgLayer:addChild(allianceLb)
    
    valueLb = GetTTFLabel(allianceName, fontSize)
    valueLb:setAnchorPoint(ccp(0, 0.5))
    valueLb:setPosition(allianceLb:getPositionX() + allianceLb:getContentSize().width, allianceLb:getPositionY() + allianceLb:getContentSize().height / 2)
    self.bgLayer:addChild(valueLb)
    
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), close)
    touchDialogBg:setTouchPriority(-(layerNum - 1) * 20 - 1)
    local rect = CCSizeMake(640, G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(ccp(0, 0))
    self.dialogLayer:addChild(touchDialogBg)
    
    self:show()
    
    sceneGame:addChild(self.dialogLayer, self.layerNum)
    self.dialogLayer:setPosition(getCenterPoint(sceneGame))
    return self.dialogLayer
end
