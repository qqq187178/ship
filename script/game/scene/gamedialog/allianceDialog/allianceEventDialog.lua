allianceEventDialog=commonDialog:new()

function allianceEventDialog:new(tabType,layerNum)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.leftBtn=nil
    self.expandIdx={}
    self.layerNum=layerNum
   
    return nc
end

--设置或修改每个Tab页签
function allianceEventDialog:resetTab()

    local index=0
    for k,v in pairs(self.allTabs) do
         local  tabBtnItem=v

         if index==0 then
         tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+20,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
         elseif index==1 then
         tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+24+tabBtnItem:getContentSize().width,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
         elseif index==2 then
         tabBtnItem:setPosition(521,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)

         end
         if index==self.selectedTabIndex then
             tabBtnItem:setEnabled(false)
         end
         index=index+1
    end    
    
end


function allianceEventDialog:initTableView()

    local function callBack3(...)
       return self:eventHandler3(...)
    end
    local hd3= LuaEventHandler:createHandler(callBack3)
    local height=0;
    self.tv=LuaCCTableView:createWithEventHandler(hd3,CCSizeMake(self.bgLayer:getContentSize().width-50,G_VisibleSize.height-180),nil)
    --self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(30,30))
    self.bgLayer:addChild(self.tv,2)
    self.tv:setMaxDisToBottomOrTop(120)

    local rect = CCRect(0, 0, 50, 50)
    local capInSet = CCRect(60, 20, 1, 1)
    local function touch(hd,fn,idx)

    end

    local heightQ=130
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("allianceHeaderBg.png",capInSet,touch)
    backSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-70, 38))
    backSprie:ignoreAnchorPointForPosition(false)
    backSprie:setAnchorPoint(ccp(0.5,0.5))
    backSprie:setIsSallow(false)
    backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
    backSprie:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-heightQ))
    self.bgLayer:addChild(backSprie)

    local timeLb=GetTTFLabel(getlocal("alliance_event_time"),G_t4)
    timeLb:setPosition(110,self.bgLayer:getContentSize().height-heightQ)
    timeLb:setAnchorPoint(ccp(0.5,0.5))
    self.bgLayer:addChild(timeLb,2)
    -- timeLb:setColor(G_ColorGreen2)

    local eventLb=GetTTFLabel(getlocal("alliance_event_event"),G_t4)
    eventLb:setPosition(390,self.bgLayer:getContentSize().height-heightQ)
    eventLb:setAnchorPoint(ccp(0.5,0.5))
    self.bgLayer:addChild(eventLb,2)
    -- eventLb:setColor(G_ColorGreen2)

    self.panelLineBg:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-50,self.bgLayer:getContentSize().height-120))
    self.panelLineBg:setAnchorPoint(ccp(0.5,0))
    self.panelLineBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,30))

    if allianceEventVoApi:getEventNum()<=0 then
      local function GeteventsCallback(fn,data)
          local ret,sData=base:checkServerData(data)
          if ret==true then
              if sData and sData.data and sData.data.alliance and sData.data.alliance.events then
                  allianceEventVoApi:formatData(sData.data.alliance.events)

                  if self.tv then
                      self.tv:reloadData()
                  end
                  if allianceEventVoApi:getEventNum()<=0 then
                      if self.noEventLabel then
                          self.noEventLabel:setVisible(true)
                      else
                          self.noEventLabel=GetTTFLabel(getlocal("noEventDesc"),G_t5)
                          self.noEventLabel:setAnchorPoint(ccp(0.5,0.5))
                          self.noEventLabel:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-550))
                          self.bgLayer:addChild(self.noEventLabel,1)
                          -- self.noEventLabel:setColor(G_ColorGray)
                      end
                  end
                  allianceVoApi:setUnReadEventNum(0)
              end
          end
      end
      local page=allianceEventVoApi:getPage()
      socketHelper:allianceGetevents(page,GeteventsCallback)
   else
      if self.noEventLabel then
          self.noEventLabel:setVisible(false)
      end
   end
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function allianceEventDialog:eventHandler3(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        local num=allianceEventVoApi:getEventNum()
        local isHasMore=allianceEventVoApi:isHasMore()
        if isHasMore then
            num=num+1
        end
        return num
    elseif fn=="tableCellSizeForIndex" then
        local allEvent=allianceEventVoApi:getAllEvent()
        local eventVo=allEvent[idx+1]
        local isHasMore=allianceEventVoApi:isHasMore()
        local tmpSize
        if eventVo then
            tmpSize=CCSizeMake(self.bgLayer:getContentSize().width-60,eventVo.height)
        end
        if isHasMore then
            local num=allianceEventVoApi:getEventNum()
            if idx==num then
                tmpSize=CCSizeMake(self.bgLayer:getContentSize().width-60,80)
            end
        end
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local num=allianceEventVoApi:getEventNum()
        if num<=0 then
            do return end
        end
        local isHasMore=allianceEventVoApi:isHasMore()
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

                local function GeteventsCallback(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true then
                        if sData and sData.data and sData.data.alliance and sData.data.alliance.events then
                            local addHeight=allianceEventVoApi:formatData(sData.data.alliance.events)
                            local newHasMore=allianceEventVoApi:isHasMore()
                            if allianceEventVoApi:getPage()>=1 then
                                local recordPoint = self.tv:getRecordPoint()
                                recordPoint.y=recordPoint.y-addHeight
                                if newHasMore==false then
                                    recordPoint.y=recordPoint.y+80
                                end
                                self.tv:reloadData()
                                self.tv:recoverToRecordPoint(recordPoint)
                            else
                                self.tv:reloadData()
                            end
                        end
                    end
                end
                local page=allianceEventVoApi:getPage()
                socketHelper:allianceGetevents(page,GeteventsCallback)
            end
        end
        local backSprie
        if isHasMore and idx==num then
            backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("ItemBtnMore.png",capInSet,cellClick)
            backSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-70, 80))
            backSprie:ignoreAnchorPointForPosition(false);
            backSprie:setAnchorPoint(ccp(0.5,0.5));
            backSprie:setTag(idx)
            backSprie:setIsSallow(false)
            backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
            backSprie:setPosition(ccp((self.bgLayer:getContentSize().width-70)/2,backSprie:getContentSize().height/2))
            -- cell:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-60, 80))
            cell:addChild(backSprie,1)
            
            local moreLabel=GetTTFLabel(getlocal("showMore"),G_t5)
            moreLabel:setPosition(getCenterPoint(backSprie))
            backSprie:addChild(moreLabel,2)
            
            do return cell end
        end

        local allEvent=allianceEventVoApi:getAllEvent()
        local eventVo=allEvent[idx+1]
        if eventVo==nil then
            do return end
        end
        local height=eventVo.height
        local message=eventVo.message

        local timeStr=allianceEventVoApi:getTimeStr(eventVo.time)
        local timeLabel=GetTTFLabel(timeStr,G_t6)
        timeLabel:setAnchorPoint(ccp(0.5,0.5))
        timeLabel:setPosition(ccp(79,height/2))
        cell:addChild(timeLabel,1)

        local textLabel=GetTTFLabelWrap(message,G_t6,CCSizeMake(eventVo.width,height),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        textLabel:setAnchorPoint(ccp(0.5,0.5))
        textLabel:setPosition(ccp(370,height/2))
        cell:addChild(textLabel,1)

        if eventVo.isFight then
            -- timeLabel:setColor(G_ColorBlue)
            -- textLabel:setColor(G_ColorBlue)
          else
            timeLabel:setColor(G_ownedColor)
            textLabel:setColor(G_ownedColor)
        end

        local lineSp=CCSprite:createWithSpriteFrameName("LineCross.png")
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
           
    elseif fn=="ccScrollEnable" then
        if newGuidMgr:isNewGuiding()==true then
            return 0
        else
            return 1
        end
    end
end

--点击tab页签 idx:索引
function allianceEventDialog:tabClick(idx)
    PlayEffect(audioCfg.mouseClick)
    for k,v in pairs(self.allTabs) do
         if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
            self:tabClickColor(idx)
            self:doUserHandler()
         else
            v:setEnabled(true)
         end
    end
    self:resetForbidLayer()
end

--用户处理特殊需求,没有可以不写此方法
function allianceEventDialog:doUserHandler()

end

--点击了cell或cell上某个按钮
function allianceEventDialog:cellClick(idx)
    if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
        if self.expandIdx["k"..(idx-1000)]==nil then
                self.expandIdx["k"..(idx-1000)]=idx-1000
                self.tv:openByCellIndex(idx-1000,120)
        else
            self.expandIdx["k"..(idx-1000)]=nil
            self.tv:closeByCellIndex(idx-1000,800)
        end
    end
end

function allianceEventDialog:tick()
    

    
end

function allianceEventDialog:dispose()
    local data={key="alliance_scene_event_title"}
    eventDispatcher:dispatchEvent("allianceFunction.numChanged",data)
    self.expandIdx=nil
    self=nil
end




