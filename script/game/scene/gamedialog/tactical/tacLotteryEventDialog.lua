--战术组件探宝事件面板
tacLotteryEventDialog=commonDialog:new()

function tacLotteryEventDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.eventList = nil
    self.page = 1
    self.hasMore = false
    self.cellHeight=80
    self.noLb = nil
    self.tv = nil
    return nc
end

--设置对话框里的tableView
function tacLotteryEventDialog:initTableView()
    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-20,G_VisibleSizeHeight-120),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(10,30))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)

    self.noLb = GetTTFLabelWrap(getlocal("email_zanwu"),G_t5,CCSizeMake(G_VisibleSizeWidth-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.noLb:setAnchorPoint(ccp(0.5,0.5))
    self.noLb:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight*0.5+100))
    self.bgLayer:addChild(self.noLb)

    self:updateData()
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function tacLotteryEventDialog:eventHandler(handler,fn,idx,cel)
   if fn=="numberOfCellsInTableView" then
        if self.eventList == nil then
            return 0
        end
        local num=SizeOfTable(self.eventList)
        if self.hasMore == true then
           num=num+1
        end
        return num
   elseif fn=="tableCellSizeForIndex" then
       return  CCSizeMake(G_VisibleSizeWidth-20,self.cellHeight)
   elseif fn=="tableCellAtIndex" then
        local num=SizeOfTable(self.eventList)
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local backSprie
        if self.hasMore == true and idx==num then
            local function cellClick(hd,fn,idx)
                self:cellClick(idx)
            end
            backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("ItemBtnMore.png",CCRect(20, 20, 10, 10),cellClick)
            backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-20, self.cellHeight))
            backSprie:setAnchorPoint(ccp(0,1))
            backSprie:setIsSallow(false)
            backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
            backSprie:setTag(idx)
            cell:addChild(backSprie)
            backSprie:setPosition(ccp(0,self.cellHeight))
            
            local moreLabel=GetTTFLabel(getlocal("showMore"),G_t5)
            moreLabel:setPosition(getCenterPoint(backSprie))
            backSprie:addChild(moreLabel,2)
            do return cell end
        end

        backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
        backSprie:setContentSize(CCSize(G_VisibleSizeWidth-20,self.cellHeight-4))

        backSprie:setAnchorPoint(ccp(0,1))
        cell:addChild(backSprie)
        backSprie:setPosition(ccp(0,self.cellHeight))
                
        local timeStr = ""
        local msgStr = ""
        if self.eventList then
            local eventVo = self.eventList[idx+1]
            if eventVo then
                timeStr = G_getDateStr(eventVo:getTs())
                local taskQuality = eventVo:getTaskQuality()
                local eventType = eventVo:getType()
                local qualityStr = getlocal("tacLottery_quality"..taskQuality)
                if eventType then
                    if eventType == 1 or eventType == 6 or eventType == 7 then
                        msgStr = getlocal("tacLottery_event_type"..eventType,{qualityStr})
                    else
                        local nameStr = eventVo:getName()
                        msgStr = getlocal("tacLottery_event_type"..eventType,{nameStr, qualityStr})
                    end
                end
            end
        end
        local timeLabel=GetTTFLabel(timeStr,G_t5)
        timeLabel:setAnchorPoint(ccp(0,0.5))
        timeLabel:setPosition(5,backSprie:getContentSize().height/2)
        backSprie:addChild(timeLabel)

        local msgLabel=GetTTFLabelWrap(msgStr,G_t5,CCSizeMake(backSprie:getContentSize().width-timeLabel:getContentSize().width-15,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        msgLabel:setAnchorPoint(ccp(0,0.5))
        msgLabel:setPosition(timeLabel:getContentSize().width+10,backSprie:getContentSize().height/2)
        backSprie:addChild(msgLabel)
        return cell
   elseif fn=="ccTouchBegan" then
       self.isMoved=false
       return true
   elseif fn=="ccTouchMoved" then
       self.isMoved=true
   elseif fn=="ccTouchEnded"  then
       
   end
end

--用户处理特殊需求,没有可以不写此方法
function tacLotteryEventDialog:doUserHandler()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
end


--点击了cell或cell上某个按钮
function tacLotteryEventDialog:cellClick(idx)
    if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
        local num=SizeOfTable(self.eventList)
        if self.hasMore and idx == num then
            PlayEffect(audioCfg.mouseClick)
            self.page = self.page + 1
            self:updateData()
        end
    end
end


function tacLotteryEventDialog:updateData()
    local function getHandler(eventList,hasMore,page)
        self.eventList = eventList
        self.hasMore = hasMore
        self.page = page
        if self.eventList == nil or SizeOfTable(self.eventList) == 0 then
            self.noLb:setVisible(true)
        else
            self.noLb:setVisible(false)
        end
        if self~=nil and self.tv~=nil then
            self.tv:reloadData()
        end
    end
    tacticalVoApi:getLotteryEvent(self.page,getHandler)
end

function tacLotteryEventDialog:dispose()
    self.eventList = nil
    self.page = nil
    self.hasMore = nil
    self.cellHeight=nil
    self.noLb = nil
    self.tv = nil
    self=nil
end