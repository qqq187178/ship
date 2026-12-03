dimensionalWarEventDialog=commonDialog:new()

function dimensionalWarEventDialog:new(layerNum)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    -- self.layerNum=layerNum
    self.cellHeght=230
    self.roundTab={}
    self.noRecordLb=nil
    self.canClick=false
    self.lastHeadNum=0
    self.headNum=0

    return nc
end

--设置对话框里的tableView
function dimensionalWarEventDialog:initTableView()
    local function tmpFunc()
    end
    if self.panelLineBg then
        self.panelLineBg:removeFromParentAndCleanup(true)
        self.panelLineBg = nil
    end
    self.panelLineBg = LuaCCScale9Sprite:createWithSpriteFrameName("dWar_event_bigBg.png",CCRect(14, 14, 2, 2),tmpFunc)
    self.panelLineBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height/2-30))
    self.panelLineBg:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-30,G_VisibleSize.height-105))
    self.bgLayer:addChild(self.panelLineBg)

    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-30,self.bgLayer:getContentSize().height-180),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(15,90))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)

    self:doUserHandler()
end

function dimensionalWarEventDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        local eventList=dimensionalWarVoApi:getEventList()
        local num=SizeOfTable(eventList)
        local hasMore=dimensionalWarVoApi:getHasMore()
        if hasMore==true then
            num=num+1
        end
        return num
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        local eventList=dimensionalWarVoApi:getEventList()
        local num=SizeOfTable(eventList)
        local hasMore=dimensionalWarVoApi:getHasMore()
        if hasMore==true and num==idx then
            tmpSize=CCSizeMake(self.bgLayer:getContentSize().width-30,80)
        elseif eventList and eventList[idx+1] and eventList[idx+1].showRound==1 then
            tmpSize=CCSizeMake(self.bgLayer:getContentSize().width-30,self.cellHeght+60)
        else
            tmpSize=CCSizeMake(self.bgLayer:getContentSize().width-30,self.cellHeght)
        end
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local width=self.bgLayer:getContentSize().width-30
        local height=self.cellHeght
        local eventList=dimensionalWarVoApi:getEventList()
        local num=SizeOfTable(eventList)
        local hasMore=dimensionalWarVoApi:getHasMore()
        if hasMore==true and num==idx then
            local capInSet = CCRect(20, 20, 10, 10);
            local function cellClick(hd,fn,idx)
                return self:cellClick(idx)
            end
            local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("ItemBtnMore.png",capInSet,cellClick)
            backSprie:setContentSize(CCSizeMake(width, 80-2))
            backSprie:ignoreAnchorPointForPosition(false);
            backSprie:setAnchorPoint(ccp(0,0));
            backSprie:setTag(idx)
            backSprie:setIsSallow(false)
            backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
            backSprie:setPosition(ccp(15,0));
            cell:addChild(backSprie,1)
            
            local moreLabel=GetTTFLabel(getlocal("showMoreTen"),G_t11)
            moreLabel:setPosition(getCenterPoint(backSprie))
            backSprie:addChild(moreLabel,2)
            do return cell end
        end
        
        if eventList==nil or eventList[idx+1]==nil then
            do return cell end
        end
        
        local eventData=eventList[idx+1]
        local aType=eventData.aType         --1行动，2事件
        local oldStatus=eventData.oldStatus --0幸存，1亡者，2死亡
        local status=eventData.status       --0幸存，1亡者，2死亡
        local type=eventData.type           --这次事件具体类型
        local subType=eventData.subType     --这次事件类型的小类型
        local param=eventData.param
        local isBattle=eventData.isBattle   --是否发生战斗，0没有，1有
        local action=eventData.action
        local point=eventData.point
        local round=eventData.round
        local isHigh=eventData.isHigh
        local gold=eventData.gold or 0
        if (type==11 or type==12) and param and param[1] then
            subType=(tonumber(param[1]) or tonumber(RemoveFirstChar(param[1])))
        end
        local descStr,titleStr=dimensionalWarVoApi:getEventDesc(eventData)
        
        if eventData and eventData.showRound==1 then
            self.headNum=self.headNum+1
            local leftTitle = LuaCCScale9Sprite:createWithSpriteFrameName("dWar_event_title2.png",CCRect(51, 5, 2, 2),function()end)
            leftTitle:setContentSize(CCSizeMake(width,leftTitle:getContentSize().height))
            local titleBg = LuaCCScale9Sprite:createWithSpriteFrameName("dWar_event_title.png",CCRect(101, 23, 2, 1),function()end)
            titleBg:setContentSize(CCSizeMake(400,titleBg:getContentSize().height))
            titleBg:setPosition(ccp(width/2,self.cellHeght+60/2))
            
            
            leftTitle:setAnchorPoint(ccp(0,0))
            leftTitle:setPosition(ccp(0,titleBg:getPositionY()-titleBg:getContentSize().height/2 - 5))

            cell:addChild(leftTitle)
            cell:addChild(titleBg)

            local roundStr=getlocal("dimensionalWar_round",{round})
            local roundLb=GetTTFLabel(roundStr,G_t4)
            roundLb:setPosition(ccp(width/2,self.cellHeght+60/2))
            roundLb:setPosition(getCenterPoint(titleBg))
            titleBg:addChild(roundLb,1)
        end

        local background=LuaCCScale9Sprite:createWithSpriteFrameName("dWar_event_boxBg.png",CCRect(20, 20, 1, 1),function()end)
        background:setTouchPriority(-(self.layerNum-1)*20-2)
        background:setAnchorPoint(ccp(0,0))
        background:setContentSize(CCSizeMake(width,height-5))
        background:setPosition(ccp(0,5))
        cell:addChild(background)

        local bgHeight=60
        local bgSp = LuaCCScale9Sprite:createWithSpriteFrameName("dWar_event_bg"..status..".png",CCRect(20,20,4,4),function()end)

        if bgSp then
            bgSp:setAnchorPoint(ccp(0.5,1))
            bgSp:setContentSize(CCSizeMake(width-10,bgHeight))
            bgSp:setPosition(ccp(width/2,height-10))
            background:addChild(bgSp,1)
        end

        local titleLb=GetTTFLabelWrap(titleStr,G_t5,CCSizeMake(400,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        titleLb:setAnchorPoint(ccp(0,0.5))
        titleLb:setPosition(30,height-bgHeight/2-5)
        cell:addChild(titleLb,2)
        
        local iconScale=1
        local statusSp=CCSprite:createWithSpriteFrameName("survive"..(status+1)..".png")
        if statusSp then
            statusSp:setAnchorPoint(ccp(0.5,0.5))
            statusSp:setPosition(width-35,height-bgHeight/2-5)
            cell:addChild(statusSp,2)
            statusSp:setScale(iconScale)
        end
        local statusStr=getlocal("dimensionalWar_status"..status)
        local statusLb=GetTTFLabel(statusStr,G_t6)
        statusLb:setAnchorPoint(ccp(1,0.5))
        statusLb:setPosition(width-65,height-bgHeight/2-5)
        cell:addChild(statusLb,2)

        local descLb=GetTTFLabelWrap(descStr,G_t5,CCSizeMake(width-40-80,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        descLb:setAnchorPoint(ccp(0,0.5))
        descLb:setPosition(ccp(10,height/2-5))
        cell:addChild(descLb,2)

        local function operateHandler(tag,object) 
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            if tag==11 then
                local function sendReport(reportData,contentStr)
                    contentStr=getlocal("dimensionalWar_chat_head",{round,statusStr,titleStr})..contentStr
                    G_sendReportChat(self.layerNum,contentStr,reportData,12,nil,true)
                end
                local reportData={}
                if isBattle==1 and eventData.id then
                    local function getReportCallback1(report)
                        if report then
                            reportData=report
                            local contentStr=descStr..getlocal("dimensionalWar_click_look")
                            sendReport(reportData,contentStr)
                        end
                    end
                    dimensionalWarVoApi:getEventReport(eventData.id,getReportCallback1)
                else
                    sendReport(reportData,descStr)
                end
            elseif tag==12 then
                if isBattle==1 and eventData.id then
                    local function getReportCallback(report)
                        if report and SizeOfTable(report)>0 then
                            local data={data={report=report},isAttacker=true,isReport=true}
                            battleScene:initData(data,self.layerNum+1)
                        else
                            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("fight_content_result_no_play"),true,self.layerNum+1)
                        end
                    end
                    dimensionalWarVoApi:getEventReport(eventData.id,getReportCallback)
                else
                    smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("fight_content_result_no_play"),true,self.layerNum+1)
                end
            end
        end
        local scale=0.6
        local sendBtn=GetButtonItem("letterBtnSend.png","letterBtnSend_Down.png","letterBtnSend_Down.png",operateHandler,11,nil,nil)
        sendBtn:setScaleX(scale)
        sendBtn:setScaleY(scale)
        local sendSpriteMenu=CCMenu:createWithItem(sendBtn)
        sendSpriteMenu:setAnchorPoint(ccp(0.5,0.5))
        sendSpriteMenu:setTouchPriority(-(self.layerNum-1)*20-2)
        sendSpriteMenu:setPosition(ccp(width-60,bgHeight/2+10))
        cell:addChild(sendSpriteMenu,1)

        if isBattle==1 then
            local replayBtn=GetButtonItem("letterBtnPlay.png","letterBtnPlay_Down.png","letterBtnPlay_Down.png",operateHandler,12,nil,nil)
            replayBtn:setScaleX(scale)
            replayBtn:setScaleY(scale)
            local replaySpriteMenu=CCMenu:createWithItem(replayBtn)
            replaySpriteMenu:setAnchorPoint(ccp(0.5,0.5))
            replaySpriteMenu:setTouchPriority(-(self.layerNum-1)*20-2)
            replaySpriteMenu:setPosition(ccp(width-60,bgHeight+10+30))
            cell:addChild(replaySpriteMenu,1)
        end

        local actionStr=""
        if action>0 then
            actionStr="-"..action
        else
            actionStr=action
        end
        local ssz = 25
        if G_getCurChoseLanguage()=="ru" then
            ssz = 20
        end
        local actionLb=GetTTFLabel(getlocal("dimensionalWar_event_action_power",{actionStr}),G_t12)
        actionLb:setAnchorPoint(ccp(0,0.5))
        actionLb:setPosition(10,bgHeight/2+10)
        cell:addChild(actionLb,2)
        -- actionLb:setColor(G_ColorRed)
        local pointLb=GetTTFLabel(getlocal("serverwar_reward_desc2",{point}),G_t11)
        pointLb:setAnchorPoint(ccp(0,0.5))
        pointLb:setPosition(width/2-90,bgHeight/2+10)
        cell:addChild(pointLb,2)
        -- pointLb:setColor(G_ColorGreen)
        if gold and tonumber(gold)>0 then
            local goldLb=GetTTFLabel(tostring(gold),G_t11)
            goldLb:setAnchorPoint(ccp(0,0.5))
            goldLb:setPosition(width/2+30,bgHeight/2+10)
            cell:addChild(goldLb,2)
            -- goldLb:setColor(G_ColorYellowPro)
            local goldSp=CCSprite:createWithSpriteFrameName("IconGold.png")
            goldSp:setPosition(ccp(goldLb:getPositionX() + goldLb:getContentSize().width + 20,bgHeight/2+10))
            cell:addChild(goldSp,2)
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

--用户处理特殊需求,没有可以不写此方法
function dimensionalWarEventDialog:doUserHandler()
    local maxStr=getlocal("dimensionalWar_report_desc")
    local maxLb=GetTTFLabelWrap(maxStr,G_t15,CCSizeMake(self.bgLayer:getContentSize().width-60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    maxLb:setAnchorPoint(ccp(0,0.5))
    maxLb:setPosition(ccp(30,45+maxLb:getContentSize().height/2))
    self.bgLayer:addChild(maxLb)
    -- maxLb:setColor(G_ColorYellowPro)

    self.noRecordLb=GetTTFLabelWrap(getlocal("plat_war_no_report"),G_t5,CCSizeMake(self.bgLayer:getContentSize().width-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.noRecordLb:setAnchorPoint(ccp(0.5,0.5))
    self.noRecordLb:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height/2))
    self.bgLayer:addChild(self.noRecordLb,2)
    -- self.noRecordLb:setColor(G_ColorYellowPro)
    
    self:tick()
end

function dimensionalWarEventDialog:cellClick(idx)
    if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
        PlayEffect(audioCfg.mouseClick)
        local eventList=dimensionalWarVoApi:getEventList()
        local num=SizeOfTable(eventList)
        local hasMore=dimensionalWarVoApi:getHasMore()
        local nextHasMore=false
        if hasMore and tostring(idx)==tostring(num) then
            local function eventListCallback()
                self.canClick=true
                local eventList1=dimensionalWarVoApi:getEventList()
                local newNum=SizeOfTable(eventList1)
                local diffNum=newNum-num
                local nextHasMore=dimensionalWarVoApi:getHasMore()
                local recordPoint=self.tv:getRecordPoint()
                self.lastHeadNum=self.headNum
                self.headNum=0
                self.tv:reloadData()
                local headDiffNum=self.headNum-self.lastHeadNum
                recordPoint.y=-(diffNum)*self.cellHeght-headDiffNum*60+recordPoint.y
                if nextHasMore then
                else
                    recordPoint.y=recordPoint.y+80
                end
                self.tv:recoverToRecordPoint(recordPoint)
                self.canClick=false
            end
            if self.canClick==false then
                dimensionalWarVoApi:formatEventList(eventListCallback,false)
            end
        end
    end
end

function dimensionalWarEventDialog:tick()
    if self and self.noRecordLb then
        local eventList=dimensionalWarVoApi:getEventList()
        if eventList and SizeOfTable(eventList)>0 then
            self.noRecordLb:setVisible(false)
        else
            self.noRecordLb:setVisible(true)
        end
    end
end

function dimensionalWarEventDialog:dispose()
    self.lastHeadNum=0
    self.headNum=0
    self.canClick=false
    self.roundTab={}
    self.noRecordLb=nil
end




