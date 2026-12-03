-- 夺海奇兵 兑换兵池记录
killRaceTroopBuyRecordDialog=commonDialog:new()

function killRaceTroopBuyRecordDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.recordList = nil
    nc.recordNum = 0

    return nc
end

function killRaceTroopBuyRecordDialog:initDesc()
    self.topforbidSp:setPosition(ccp(-9999,-9999))
    self.bottomforbidSp:setPosition(ccp(-9999,-9999))
    self.panelLineBg:setContentSize(CCSizeMake(self.panelLineBg:getContentSize().width,self.panelLineBg:getContentSize().height+70))
    self.panelLineBg:setAnchorPoint(ccp(0.5,0))
    self.panelLineBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,25))

    local fontSize = 25
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
        fontSize =22
    end

    local function touch()
    end
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("letterBgWrite.png",CCRect(20, 20, 10, 10),touch)
    backSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-50, self.bgLayer:getContentSize().height-123))
    backSprie:ignoreAnchorPointForPosition(false)
    backSprie:setAnchorPoint(ccp(0.5,0))
    backSprie:setIsSallow(false)
    backSprie:setTouchPriority(-(self.layerNum-1)*20-1)
    backSprie:setOpacity(0)
    backSprie:setPosition(ccp(self.bgLayer:getContentSize().width/2,28))
    self.bgLayer:addChild(backSprie)

    local headSprie =LuaCCScale9Sprite:createWithSpriteFrameName("allianceHeaderBg.png",CCRect(20, 20, 10, 10),touch)
    headSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-45, 40))
    headSprie:ignoreAnchorPointForPosition(false)
    headSprie:setAnchorPoint(ccp(0.5,1))
    headSprie:setIsSallow(false)
    headSprie:setTouchPriority(-(self.layerNum-1)*20-2)
    headSprie:setPosition(ccp(backSprie:getContentSize().width/2,backSprie:getContentSize().height-2))
    backSprie:addChild(headSprie,1)

    local timeLb=GetTTFLabel(getlocal("alliance_event_time"),fontSize)
    timeLb:setPosition(95,headSprie:getContentSize().height/2)
    timeLb:setAnchorPoint(ccp(0.5,0.5))
    headSprie:addChild(timeLb,2)
    timeLb:setColor(G_ColorServerLocalBlue)

    local recordLb=GetTTFLabel(getlocal("serverwar_point_record"),fontSize)
    recordLb:setPosition(390,headSprie:getContentSize().height/2)
    recordLb:setAnchorPoint(ccp(0.5,0.5))
    headSprie:addChild(recordLb,2)
    recordLb:setColor(G_ColorServerLocalBlue)

    local noRecordLb=GetTTFLabelWrap(getlocal("serverwar_point_no_record"),30,CCSizeMake(backSprie:getContentSize().width-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    noRecordLb:setAnchorPoint(ccp(0.5,0.5))
    noRecordLb:setPosition(getCenterPoint(backSprie))
    backSprie:addChild(noRecordLb,1)
    noRecordLb:setColor(G_ColorYellowPro)
    noRecordLb:setVisible(false)

    -- 取得记录数据
    local recordData = killRaceVoApi:getTroopBuyRecordData()
    self.recordList = {} -- 封装数据
    local recordVo = nil
    local label1 = nil
    local label2 = nil
    local fleetId = nil
    local fontWidth=340
    -- 遍历记录，每一行的高度
    for k,v in pairs(recordData) do
        recordVo = {}
        recordVo.rType = v[1]
        recordVo.time = G_getDateStr(v[3])
        recordVo.height = 10+10 -- 上下间隔
        recordVo.fleetStr = "" -- 兑换的舰船字符串 拼接
        if recordVo.rType==0 then -- 自己兑换
            -- 遍历赠送的
            for kk,vv in pairs(v[2]) do
                fleetId = tonumber(RemoveFirstChar(vv[1]))
                fleetId = getlocal(tankCfg[fleetId].name)
                recordVo.fleetStr = recordVo.fleetStr..getlocal("killRace_troop_buy_record_use",{vv[2],fleetId,vv[3],fleetId}).."\n"
            end
            label1 = GetTTFLabelWrap(recordVo.fleetStr,fontSize-2,CCSizeMake(fontWidth,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            recordVo.height = recordVo.height + label1:getContentSize().height
        else -- 系统赠送
            label1 = GetTTFLabelWrap(getlocal("killRace_troop_buy_record_give"),fontSize,CCSizeMake(fontWidth,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            recordVo.height = recordVo.height + label1:getContentSize().height + 5 -- 系统与下面的文字间隔5个像素
            -- 遍历赠送的
            for kk,vv in pairs(v[2]) do
                fleetId = tonumber(RemoveFirstChar(kk))
                fleetId = getlocal(tankCfg[fleetId].name)
                recordVo.fleetStr = recordVo.fleetStr..fleetId.."x"..vv.."\n"
            end
            label2 = GetTTFLabelWrap(recordVo.fleetStr,fontSize-2,CCSizeMake(fontWidth,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            recordVo.height = recordVo.height + label2:getContentSize().height
        end
        table.insert(self.recordList,recordVo)
    end
    -- 统计行数
    self.recordNum=SizeOfTable(self.recordList)
    if self.recordNum==0 then
        noRecordLb:setVisible(true)
    else
        noRecordLb:setVisible(false)
    end
end

function killRaceTroopBuyRecordDialog:doUserHandler()
    
    local function recordCallBack()
        self:initDesc()
        
        local function callBack(...)
            return self:eventHandler(...)
        end
        local hd= LuaEventHandler:createHandler(callBack)
        self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-50,G_VisibleSizeHeight-170),nil)
        self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
        self.tv:setAnchorPoint(ccp(0,0))
        self.tv:setPosition(ccp(25,30))
        self.tv:setMaxDisToBottomOrTop(120)
        self.bgLayer:addChild(self.tv)
    end
    killRaceVoApi:requestTroopExchangeRecord(recordCallBack)
end

function killRaceTroopBuyRecordDialog:initTableView()
    
end

function killRaceTroopBuyRecordDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.recordNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(G_VisibleSizeWidth-50,self.recordList[idx+1].height)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local recordVo=self.recordList[idx+1]
        if recordVo then
            local fontWidth=340
            local width,height=G_VisibleSizeWidth-50,self.recordList[idx+1].height

            local fontSize = 25
            if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
                fontSize = 22
            end
            local timeLabel=GetTTFLabelWrap(recordVo.time,fontSize,CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            timeLabel:setAnchorPoint(ccp(0.5,1))
            timeLabel:setPosition(ccp(95,height - 15))
            cell:addChild(timeLabel,1)

            local posY = height - 15
            local posX = 0
            if recordVo.rType==1 then -- 系统赠送
                local titleLb = GetTTFLabelWrap(getlocal("killRace_troop_buy_record_give"),fontSize,CCSizeMake(fontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                titleLb:setAnchorPoint(ccp(0.5,1))
                titleLb:setPosition(ccp(400,posY))
                cell:addChild(titleLb,1)
                posY = posY - titleLb:getContentSize().height - 5
                -- posX = posX + 45
            end

            local textLabel=GetTTFLabelWrap(recordVo.fleetStr,fontSize-2,CCSizeMake(fontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            textLabel:setAnchorPoint(ccp(0.5,1))
            textLabel:setPosition(ccp(400+posX,posY))
            if recordVo.rType==1 then
                textLabel:setColor(G_ColorYellowPro)
            else
                textLabel:setColor(G_ColorServerLocalBlue)
            end
            cell:addChild(textLabel,1)

            local lineSp=CCSprite:createWithSpriteFrameName("new_result_line.png")
            lineSp:setAnchorPoint(ccp(0.5,0.5))
            lineSp:setScaleX(self.bgLayer:getContentSize().width/lineSp:getContentSize().width)
            lineSp:setScaleY(3/lineSp:getContentSize().height)
            lineSp:setPosition(ccp(self.bgLayer:getContentSize().width/2-30,0))
            cell:addChild(lineSp)
        end
        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end

function killRaceTroopBuyRecordDialog:tick()
    
end

function killRaceTroopBuyRecordDialog:refresh()

end

function killRaceTroopBuyRecordDialog:dispose()
    self.recordList = nil
    self.recordNum = nil
    self = nil
end






