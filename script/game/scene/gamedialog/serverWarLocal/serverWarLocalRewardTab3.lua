serverWarLocalRewardTab3={}

function serverWarLocalRewardTab3:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.tv=nil
    self.bgLayer=nil
    self.layerNum=nil
    self.parent=nil

    self.cellHeght=80
    self.hSpace=20
    self.noRecordLb=nil
    self.callbackNum=0
    self.descLb=nil
    
    return nc
end

function serverWarLocalRewardTab3:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self:initDesc()
    self:initTableView()
    return self.bgLayer
end

function serverWarLocalRewardTab3:initDesc()

    local descFontSize = G_getLS(25,18)

    local myFeatDescLb=GetTTFLabel(getlocal("serverwar_my_point"),descFontSize)
    myFeatDescLb:setColor(G_ColorServerLocalBlue)
    myFeatDescLb:setAnchorPoint(ccp(0,0.5))
    myFeatDescLb:setPosition(ccp(30,G_VisibleSizeHeight-180-self.hSpace))
    self.bgLayer:addChild(myFeatDescLb)

    -- 积分图标
    local pointSp = CCSprite:createWithSpriteFrameName("swl_reward_point.png")
    pointSp:setAnchorPoint(ccp(0,0.5))
    pointSp:setPosition(ccp(myFeatDescLb:getPositionX()+myFeatDescLb:getContentSize().width+5,myFeatDescLb:getPositionY()-3))
    self.bgLayer:addChild(pointSp)

    self.myFeatLb=GetTTFLabel(serverWarLocalVoApi:getPoint(),descFontSize)
    self.myFeatLb:setAnchorPoint(ccp(0,0.5))
    self.myFeatLb:setPosition(ccp(pointSp:getPositionX()+pointSp:getContentSize().width+5,myFeatDescLb:getPositionY()))
    self.bgLayer:addChild(self.myFeatLb)

    local endTime=serverWarLocalVoApi.endTime
    local cdTime=endTime-base.serverTime
    if cdTime<0 then
        cdTime=0
    end
    local str=getlocal("serverWarLocal_shop_desc",{G_getTimeStr(cdTime)})
    self.descLb=GetTTFLabelWrap(str,descFontSize,CCSizeMake(G_VisibleSizeWidth-60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    self.descLb:setAnchorPoint(ccp(0,0.5))
    self.descLb:setPosition(ccp(30,G_VisibleSizeHeight-225-self.hSpace-20))
    self.descLb:setColor(G_ColorYellowPro)
    self.bgLayer:addChild(self.descLb)

    local function touch()
    end
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("letterBgWrite.png",CCRect(20, 20, 10, 10),touch)
    backSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-60, self.bgLayer:getContentSize().height-325-self.hSpace))
    backSprie:ignoreAnchorPointForPosition(false)
    backSprie:setAnchorPoint(ccp(0.5,0))
    backSprie:setIsSallow(false)
    backSprie:setTouchPriority(-(self.layerNum-1)*20-1)
    backSprie:setPosition(ccp(self.bgLayer:getContentSize().width/2,28))
    self.bgLayer:addChild(backSprie)

    local headSprie =LuaCCScale9Sprite:createWithSpriteFrameName("allianceHeaderBg.png",CCRect(20, 20, 10, 10),touch)
    headSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-70, 38))
    headSprie:ignoreAnchorPointForPosition(false)
    headSprie:setAnchorPoint(ccp(0.5,1))
    headSprie:setIsSallow(false)
    headSprie:setTouchPriority(-(self.layerNum-1)*20-2)
    headSprie:setPosition(ccp(backSprie:getContentSize().width/2,backSprie:getContentSize().height-2))
    backSprie:addChild(headSprie,1)

    local timeLb=GetTTFLabel(getlocal("alliance_event_time"),22)
    timeLb:setPosition(110,headSprie:getContentSize().height/2)
    timeLb:setAnchorPoint(ccp(0.5,0.5))
    headSprie:addChild(timeLb,2)
    timeLb:setColor(G_ColorServerLocalBlue)

    local recordLb=GetTTFLabel(getlocal("serverwar_point_record"),22)
    recordLb:setPosition(390,headSprie:getContentSize().height/2)
    recordLb:setAnchorPoint(ccp(0.5,0.5))
    headSprie:addChild(recordLb,2)
    recordLb:setColor(G_ColorServerLocalBlue)

    self.noRecordLb=GetTTFLabelWrap(getlocal("serverwar_point_no_record"),30,CCSizeMake(backSprie:getContentSize().width-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.noRecordLb:setAnchorPoint(ccp(0.5,0.5))
    self.noRecordLb:setPosition(getCenterPoint(backSprie))
    backSprie:addChild(self.noRecordLb,1)
    self.noRecordLb:setColor(G_ColorYellowPro)
    self.noRecordLb:setVisible(false)

    self:doUserHandler()
end

function serverWarLocalRewardTab3:initTableView()
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-60,self.bgLayer:getContentSize().height-290-self.hSpace-35-50),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(30,35))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)
end

function serverWarLocalRewardTab3:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        local pointDetail=serverWarLocalVoApi:getPointDetail()
        local num=SizeOfTable(pointDetail)
        return num
    elseif fn=="tableCellSizeForIndex" then
        local pointDetail=serverWarLocalVoApi:getPointDetail()
        local tmpSize
        tmpSize=CCSizeMake(self.bgLayer:getContentSize().width-60,self.cellHeght)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local pointDetail=serverWarLocalVoApi:getPointDetail()
        local num=SizeOfTable(pointDetail)
        if num<=0 then
            do return end
        end
        local rect = CCRect(0, 0, 50, 50);
        local capInSet = CCRect(20, 20, 10, 10);
        local function cellClick(hd,fn,idx)
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                PlayEffect(audioCfg.mouseClick)
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
            end
        end
        local backSprie
        local pointDetail=serverWarLocalVoApi:getPointDetail()
        local vo=pointDetail[idx+1]
        if vo==nil then
            do return end
        end
        local width=400
        local height=self.cellHeght
        local message=vo.message
        local color=vo.color
        local time=vo.time

        local timeStr=serverWarLocalVoApi:getTimeStr(time)
        local timeLabel=GetTTFLabel(timeStr,22)
        timeLabel:setAnchorPoint(ccp(0.5,0.5))
        timeLabel:setPosition(ccp(79,height/2))
        cell:addChild(timeLabel,1)

        local textLabel=GetTTFLabelWrap(message,22,CCSizeMake(width,height),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        textLabel:setAnchorPoint(ccp(0.5,0.5))
        textLabel:setPosition(ccp(370,height/2))
        cell:addChild(textLabel,1)

        timeLabel:setColor(color)
        textLabel:setColor(color)

        local lineSp=CCSprite:createWithSpriteFrameName("swl_line_cross.png")
        lineSp:setAnchorPoint(ccp(0.5,0.5))
        lineSp:setScale(0.95)
        lineSp:setPosition(ccp(self.bgLayer:getContentSize().width/2-30,0))
        cell:addChild(lineSp)

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end

function serverWarLocalRewardTab3:doUserHandler()
    if self.noRecordLb then
        local pointDetail=serverWarLocalVoApi:getPointDetail()
        local num=SizeOfTable(pointDetail)
        if num==0 then
            self.noRecordLb:setVisible(true)
        else
            self.noRecordLb:setVisible(false)
        end
    end
end

function serverWarLocalRewardTab3:tick()
    local flag=serverWarLocalVoApi:getPointDetailFlag()
    if (self.callbackNum<3 and flag==-1) then
        local function callback()
            self:doUserHandler()
            if self and self.tv then
                self.tv:reloadData()
            end
            self.callbackNum=0
        end
        serverWarLocalVoApi:setPointDetailFlag(-1)
        serverWarLocalVoApi:formatPointDetail(callback)
        self.callbackNum=self.callbackNum+1
    elseif flag==0 then
        self:doUserHandler()
        if self and self.tv then
            self.tv:reloadData()
        end
        serverWarLocalVoApi:setPointDetailFlag(1)
    end
    if self and self.myFeatLb then
        self.myFeatLb:setString(serverWarLocalVoApi:getPoint())
    end
    if self.descLb then
        local endTime=serverWarLocalVoApi.endTime
        local cdTime=endTime-base.serverTime
        if cdTime<0 then
            cdTime=0
        end
        local str=getlocal("serverWarLocal_shop_desc",{G_getTimeStr(cdTime)})
        self.descLb:setString(str)
    end
end

function serverWarLocalRewardTab3:refresh()

end

function serverWarLocalRewardTab3:dispose()
    self.tv=nil
    self.bgLayer=nil
    self.layerNum=nil
    self.cellHeght=nil
    self.hSpace=nil
    self.noRecordLb=nil
    self.callbackNum=0
    self.descLb=nil
end






