--我的奖券小面板
acBbwMySDialog=smallDialog:new()
function acBbwMySDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    return nc
end

function acBbwMySDialog:init(layerNum)
    self.isTouch=nil
    self.layerNum=layerNum
    self.bgSize=CCSizeMake(600,700)
    local function close()
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end
    self.bgLayer=G_getNewDialogBg(self.bgSize,getlocal("ac_bbw_ticket_my"),G_getLS(24,20),nil,self.layerNum,true,close)
    self.dialogLayer=CCLayer:create()

    self.bgLayer:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
    self.bgLayer:setTouchPriority(-(layerNum-1)*20-2)
    self.dialogLayer:addChild(self.bgLayer,2)
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    -- self.dialogLayer:setBSwallowsTouches(true)

    local tvBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function ()end)
    tvBg:setContentSize(CCSizeMake(self.bgSize.width-4,self.bgSize.height - 50 - 20))
    tvBg:setAnchorPoint(ccp(0.5,0))
    tvBg:setPosition(ccp(self.bgSize.width*0.5, 10))
    self.bgLayer:addChild(tvBg)

    local todayTb,preDayTb = acBbwVoApi:getMyTicket()
    local len1,len2 = 0,0
    local num1,num2 = 1,1
    if todayTb then
        len1 = SizeOfTable(todayTb)
        num1 = num1 + math.ceil(len1/2)
    end
    if preDayTb then
        len2 = SizeOfTable(preDayTb)
        num2 = num2 + math.ceil(len2/2)
    end 
    local function tvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return num1+num2
        elseif fn=="tableCellSizeForIndex" then
            if idx == 0 or idx == num1 then
                return  CCSizeMake(self.bgSize.width,50)
            end
            return  CCSizeMake(self.bgSize.width,80)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()
            local cellH = 50
            local posY = cellH * 0.5
            if idx == 0 or idx == num1 then
                local lineSp = CCSprite:createWithSpriteFrameName("common_line_2.png")
                lineSp:setAnchorPoint(ccp(0.5,0))
                lineSp:setPosition(ccp(self.bgSize.width*0.5,0))
                cell:addChild(lineSp)
                
                local tipStr = ""
                if (idx == 0 and len1 == 0) or (idx == num1 and len2 == 0) then
                    tipStr = ": "..getlocal("email_zanwu")
                end
                local titleLb = GetTTFLabelWrap(getlocal("ac_bbw_ticket_my"..(idx==0 and 1 or 2))..tipStr,G_t5,CCSizeMake(self.bgSize.width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                titleLb:setPosition(CCPointMake(self.bgSize.width*0.5,posY))
                cell:addChild(titleLb)
                do return cell end
            end
            cellH = 80
            posY = cellH * 0.5
            local tickData
            local index
            for i=1,2 do
                tickData = nil
                if idx < num1 then
                    index = (idx-1) * 2 + i
                    if index <= len1 then
                        tickData = todayTb[index]
                    end
                else
                    index = (idx-num1-1) * 2 + i
                    if index <= len2 then
                        tickData = preDayTb[index]
                    end
                end
                if tickData then
                    local lbTicket=GetTTFLabel(tostring(tickData),G_t5)
                    lbTicket:setAnchorPoint(ccp(0.5,0.5))
                    if i == 1 then
                        lbTicket:setPosition(self.bgSize.width * 0.3, posY)
                    else
                        lbTicket:setPosition(self.bgSize.width * 0.7, posY)
                    end
                    cell:addChild(lbTicket)
                end
            end
            -- local lineSp = CCSprite:createWithSpriteFrameName("common_line_2.png")
            -- lineSp:setAnchorPoint(ccp(0.5,0))
            -- lineSp:setPosition(ccp(self.bgSize.width*0.5,0))
            -- cell:addChild(lineSp)
            return cell
        elseif fn=="ccTouchBegan" then
            isMoved=false
            return true
        elseif fn=="ccTouchMoved" then
            isMoved=true
        elseif fn=="ccTouchEnded"  then

        end
    end
    local hd= LuaEventHandler:createHandler(tvCallBack)
    local tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(tvBg:getContentSize().width,tvBg:getContentSize().height-10),nil)
    tv:setTableViewTouchPriority(-(layerNum-1)*20-3)
    tv:setPosition(ccp(0,5))
    tvBg:addChild(tv)
    tv:setMaxDisToBottomOrTop(80)

    self:show() 
    
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(0,0,10,10),close)
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
    self.dialogLayer:addChild(touchDialogBg,1)

    sceneGame:addChild(self.dialogLayer,self.layerNum)
    return self.dialogLayer
end

function acBbwMySDialog:dispose()
    self = nil
end