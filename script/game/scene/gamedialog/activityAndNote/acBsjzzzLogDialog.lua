-- 宝石精准转置 log弹板
acBsjzzzLogDialog=smallDialog:new()

function acBsjzzzLogDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acBsjzzzLogDialog:init(layerNum,dialogSize,logList)
    self.layerNum = layerNum
    
    self.washLog = {}
    if logList then
        self.washLog = logList
    end

    local function nilFunc()

    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),nilFunc)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=dialogSize
    self.bgLayer:setContentSize(dialogSize)

    self.dialogLayer:addChild(self.bgLayer,1)
	self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)

    local function close()
        if G_checkClickEnable()==false then
          do
              return
          end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end 
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    -- 关闭按钮
    local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    self.closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(self.closeBtn,2)

    -- 标题
    local tfs = G_getLS(24,20)
    local titleStr = getlocal("ac_bsjzzz_lb13")
    local titleLb=GetTTFLabelWrap(titleStr,tfs,CCSizeMake(400,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    local posX = titleLb:getContentSize().width/2 - (self.bgSize.width/2 - closeBtnItem:getContentSize().width)
    if posX < 0 then
        posX = 0
    end
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.bgSize.width/2 - posX,self.bgSize.height-23))
    dialogBg:addChild(titleLb,1)
    titleLb:setColor(G_ColorYellowPro)

    local blackBgPosY = 40

    -- 底下的黑背景
    local blackBgHeight = titleLb:getPositionY() - G_getH(titleLb)/2 - 20 - blackBgPosY
    local blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),nilFunc)
    blackBg:setContentSize(CCSize(self.bgSize.width-4,blackBgHeight))
    blackBg:setAnchorPoint(ccp(0.5,0))
    blackBg:setPosition(self.bgSize.width/2,blackBgPosY)
    self.bgLayer:addChild(blackBg,1)

    self.tvH = blackBgHeight - 10

    self:initContent() -- 主体内容

	local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc)
	touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
	local rect=CCSizeMake(640,G_VisibleSizeHeight)
	touchDialogBg:setContentSize(rect)
	touchDialogBg:setOpacity(180)
	touchDialogBg:setPosition(ccp(0,0))
	self.dialogLayer:addChild(touchDialogBg)

	self:show()

	sceneGame:addChild(self.dialogLayer,self.layerNum)
	self.dialogLayer:setPosition(getCenterPoint(sceneGame))
	return self.dialogLayer
    
end

function acBsjzzzLogDialog:initContent()
    local fontSize = G_getLS(20,18)
    local noDataLb = G_addLb(self.bgLayer, ccp(self.bgSize.width/2, self.tvH/2 + 10), getlocal("serverWarLocal_noData"), fontSize, {anchorCcp=ccp(0.5, 0.5)})
    noDataLb:setVisible(#self.washLog <= 0)

    -- tv
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.bgSize.width, self.tvH), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setPosition(ccp(0, 45))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv, 2)
end

function acBsjzzzLogDialog:formatMsg(recordData)
    local str = ""
    if recordData then
        -- 颜色
        local colorStr = ""
        if recordData[5] then
            colorStr = getlocal("stone_name_color_"..recordData[5])
        end
        -- 属性值
        local valueStr = "0"

        -- 属性名
        local skillStr = getlocal("alliance_info_content")
        if recordData[3] then
            local skillCfg = alienStoneCfg.skill[recordData[3]]
            if skillCfg.skilltype==1 then
                skillStr = getlocal("property_"..skillCfg.attr)
            end
            if recordData[4] then
                if skillCfg.attr == "arp" or skillCfg.attr == "armor" or skillCfg.attr == "first" then
                    valueStr = tostring(recordData[4])
                    str = getlocal("ac_bsjzzz_lb14",{colorStr, valueStr, skillStr})
                else
                    valueStr = tostring(recordData[4]*100)
                    str = getlocal("ac_bsjzzz_lb16",{colorStr, valueStr, skillStr})
                end
            end
        end
        
    end
    return str
end

function acBsjzzzLogDialog:eventHandler(handler,fn,idx,cel)
    local cellHeight = 100
    if fn=="numberOfCellsInTableView" then
        return #self.washLog
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.bgSize.width,cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellIndex = idx + 1
        local cellData = self.washLog[idx + 1]
        local fontSize = G_getLS(20, 18)

        -- 转置时间
        local timeStr = ""
        if cellData[1] then
            timeStr = G_getDataTimeStr(cellData[1])
        end
        local lb1=G_addLb(cell, ccp(20, cellHeight), timeStr, fontSize, {anchorCcp=ccp(0,1)})

        -- 转置记录
        local recordStr = self:formatMsg(cellData)
        G_addWrapLb(cell, ccp(20, lb1:getPositionY() - G_getH(lb1) - 10), recordStr, fontSize, self.bgSize.width - 40, {anchorCcp=ccp(0, 1), lbType="left"})        

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end

function acBsjzzzLogDialog:dispose()
    self.washLog = nil
	self.layerNum = nil
    self.bgSize = nil
    self.tvH = nil
    self.tv = nil
    self.noDataLb = nil

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
	end
	if self.dialogLayer~=nil then
        self.dialogLayer:removeFromParentAndCleanup(true)
        self.dialogLayer = nil
    end
    self = nil
end