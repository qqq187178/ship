
-- 平台战 参赛信息
platWarMatchInfoSD = smallDialog:new()
function platWarMatchInfoSD:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.dialogWidth = 500
    nc.dialogHeight = 400
    
    return nc
end

function platWarMatchInfoSD:dispose()
    
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
    
end

function platWarMatchInfoSD:init(layerNum, parent, closeCallBack)
    
    self.layerNum = layerNum
    self.parent = parent
    self.closeCallBack = closeCallBack
    
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("TankInforPanel.png", CCRect(130, 50, 1, 1), function()end)
    dialogBg:setContentSize(CCSizeMake(self.dialogWidth, self.dialogHeight))
    dialogBg:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.bgLayer = dialogBg
    
    self.dialogLayer = CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer, 2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.dialogLayer:setBSwallowsTouches(true)
    self:show()
    
    self.blackBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), function()end)
    self.blackBg:setContentSize(CCSize(self.dialogWidth - 4, self.dialogHeight - 60))
    self.blackBg:setAnchorPoint(ccp(0.5, 1))
    self.blackBg:setPosition(self.dialogWidth / 2, self.dialogHeight - 50)
    self.blackBg:setOpacity(0)
    self.bgLayer:addChild(self.blackBg)
    
    local bgWidth = self.blackBg:getContentSize().width
    local bgHeight = self.blackBg:getContentSize().height

    for k = 1, 3 do
        
        local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("common_cellBkg.png", CCRect(12, 12, 96, 96), function()end)
        backSprie:setContentSize(CCSizeMake(bgWidth, 90))
        backSprie:setAnchorPoint(ccp(0.5, 1))
        backSprie:setPosition(bgWidth / 2, bgHeight - 15 - (k - 1) * backSprie:getContentSize().height)
        backSprie:setOpacity(0)
        self.blackBg:addChild(backSprie)

        local str
        if k == 1 then
            str = getlocal("platWar_matchDesc"..k)
            local list = platWarVoApi:getServerList()
            local num = SizeOfTable(list)
            for kk,vv in pairs(list) do
                str = str .. vv[2]
                if kk ~= num then
                    str = str .. getlocal("alliance_join_condition_and")
                end
            end
        elseif k == 2 then
            str = getlocal("platWar_matchDesc"..k,{platWarVoApi:getPlatWarCfg("rankLimit")})
        elseif k == 3 then
            str = getlocal("platWar_matchDesc"..k)
        end
        
        local infoLb = GetTTFLabelWrap(str, G_t5, CCSizeMake(backSprie:getContentSize().width - 50, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
        infoLb:setAnchorPoint(ccp(0.5, 0.5))
        infoLb:setPosition(bgWidth / 2, backSprie:getContentSize().height/2)
        backSprie:addChild(infoLb)
        
    end

    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    
    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), close)
    touchDialogBg:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1)
    
    sceneGame:addChild(self.dialogLayer, self.layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    
end
