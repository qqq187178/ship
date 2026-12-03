platWarDialogSubTab33={}

function platWarDialogSubTab33:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.tv=nil
    self.bgLayer=nil
    self.layerNum=nil
	self.parent=nil

	self.cellHeght=90
	self.hSpace=50
    self.noRecordLb=nil
    self.callbackNum=0
	
    return nc
end

function platWarDialogSubTab33:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
	self.parent=parent
	self:initDesc()
	self:initTableView()
    return self.bgLayer
end

function platWarDialogSubTab33:initDesc()
	local str=getlocal("platWar_shop_desc3")
	local descLb=GetTTFLabelWrap(str,G_getLS(20,16),CCSizeMake(G_VisibleSizeWidth-55,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	descLb:setAnchorPoint(ccp(0,0.5))
	descLb:setPosition(ccp(30,G_VisibleSizeHeight-200-self.hSpace-20))
	descLb:setColor(G_ColorYellowPro)
	self.bgLayer:addChild(descLb)

    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("platWar_blueBorder1.png",CCRect(17, 9, 2, 2),function()end)
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-30, self.bgLayer:getContentSize().height-250-self.hSpace-10))
    backSprie:ignoreAnchorPointForPosition(false)
    backSprie:setAnchorPoint(ccp(0.5,0))
    backSprie:setIsSallow(false)
    backSprie:setTouchPriority(-(self.layerNum-1)*20-1)
    backSprie:setPosition(ccp(G_VisibleSizeWidth/2,10))
    self.bgLayer:addChild(backSprie)

    local headSprie =LuaCCScale9Sprite:createWithSpriteFrameName("allianceHeaderBg.png",CCRect(20, 20, 10, 10),function()end)
    headSprie:setContentSize(CCSizeMake(backSprie:getContentSize().width, 38))
    headSprie:ignoreAnchorPointForPosition(false)
    headSprie:setAnchorPoint(ccp(0.5,1))
    headSprie:setIsSallow(false)
    headSprie:setTouchPriority(-(self.layerNum-1)*20-2)
    headSprie:setPosition(ccp(backSprie:getContentSize().width/2,backSprie:getContentSize().height))
    headSprie:setOpacity(0)
    backSprie:addChild(headSprie,1)

    local timeLb=GetTTFLabel(getlocal("alliance_event_time"),G_getLS(20,16))
    timeLb:setPosition(82,headSprie:getContentSize().height/2)
    timeLb:setAnchorPoint(ccp(0.5,0.5))
    headSprie:addChild(timeLb,2)

    local recordLb=GetTTFLabel(getlocal("serverwar_point_record"),G_getLS(20,16))
    recordLb:setPosition(363,headSprie:getContentSize().height/2)
    recordLb:setAnchorPoint(ccp(0.5,0.5))
    headSprie:addChild(recordLb,2)

    self.noRecordLb=GetTTFLabelWrap(getlocal("platWar_point_no_record"),24,CCSizeMake(300,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.noRecordLb:setAnchorPoint(ccp(0.5,0.5))
    self.noRecordLb:setPosition(getCenterPoint(backSprie))
    backSprie:addChild(self.noRecordLb,1)
    self.noRecordLb:setColor(G_ColorYellowPro)
    self.noRecordLb:setVisible(false)

    self:doUserHandler()
end

function platWarDialogSubTab33:initTableView()

    self.cellWidth = G_VisibleSizeWidth

	local function callBack(...)
		return self:eventHandler(...)
	end
	local hd= LuaEventHandler:createHandler(callBack)
	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.cellWidth,G_VisibleSizeHeight-250-40-self.hSpace-15),nil)
	self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
	self.tv:setAnchorPoint(ccp(0,0))
	self.tv:setPosition(ccp(0,15))
	self.tv:setMaxDisToBottomOrTop(120)
	self.bgLayer:addChild(self.tv)
end

function platWarDialogSubTab33:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
        return self.tvNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth,self.cellHeght)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local backSprie=CCSprite:createWithSpriteFrameName("platWar_detailCellBlue.png")
        backSprie:setPosition(ccp(self.cellWidth/2,self.cellHeght/2))
        cell:addChild(backSprie,1)

        local vo=self.pointDetail[idx+1]
        if vo==nil then
            do return end
        end
        local width=390
        local height=self.cellHeght
        local message=vo.message
        local color=vo.color
        local time=vo.time

        local timeStr=platWarVoApi:getTimeStr(time)
        local timeLabel=GetTTFLabel(timeStr,G_t5)
        timeLabel:setAnchorPoint(ccp(0.5,0.5))
        timeLabel:setPosition(ccp(80,backSprie:getContentSize().height/2))
        backSprie:addChild(timeLabel,1)

        local textLabel=GetTTFLabelWrap(message,G_getLS(20,16),CCSizeMake(width,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        textLabel:setAnchorPoint(ccp(0.5,0.5))
        textLabel:setPosition(ccp(375,backSprie:getContentSize().height/2))
        backSprie:addChild(textLabel,1)

        textLabel:setColor(color)

        return cell
	elseif fn=="ccTouchBegan" then
		self.isMoved=false
		return true
	elseif fn=="ccTouchMoved" then
		self.isMoved=true
	elseif fn=="ccTouchEnded"  then
	end
end

function platWarDialogSubTab33:doUserHandler()
    local tmpList = platWarVoApi:getPointDetail()
    self.pointDetail = {}
    self.tvNum = 0
    for k, v in pairs(tmpList) do
        -- 没有胜利结果的押注信息不显示
        if (v.type == 2 or v.type == 1) and v.roundId and platWarVoApi:getRoundStatus(v.roundId) ~= 30 then
        else
            table.insert(self.pointDetail, v)
            self.tvNum = self.tvNum + 1
        end
    end
    if self.noRecordLb then
        if self.tvNum<=0 then
            self.noRecordLb:setVisible(true)
        else
            self.noRecordLb:setVisible(false)
        end
    end
end

function platWarDialogSubTab33:tick()
	local flag=platWarVoApi:getPointDetailFlag()
    local detailExpireTime=platWarVoApi:getDetailExpireTime()
    if (self.callbackNum<3 and ((detailExpireTime and detailExpireTime>0 and base.serverTime>=detailExpireTime) or flag==-1)) then
        local function callback()
            self:doUserHandler()
            if self and self.tv then
                self.tv:reloadData()
            end
            self.callbackNum=0
        end
        platWarVoApi:setPointDetailFlag(-1)
        platWarVoApi:formatPointDetail(callback)
        self.callbackNum=self.callbackNum+1
    elseif flag==0 then
        self:doUserHandler()
        if self and self.tv then
            self.tv:reloadData()
        end
        platWarVoApi:setPointDetailFlag(1)
    end
end

function platWarDialogSubTab33:refresh()

end

function platWarDialogSubTab33:dispose()
    self.tv=nil
    self.bgLayer=nil
    self.layerNum=nil
    self.cellHeght=nil
	self.hSpace=nil
    self.noRecordLb=nil
    self.callbackNum=0
end






