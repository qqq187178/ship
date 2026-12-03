--战术组件探宝列表面板
tacLotteryListDialog=commonDialog:new()

function tacLotteryListDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.list = nil
    self.cellHeight=67
    self.noLb = nil
    self.tv = nil
    G_ap("public/allianceDomain/allianceDomainImage2")
    return nc
end

--设置对话框里的tableView
function tacLotteryListDialog:initTableView()
    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-20,G_VisibleSizeHeight-160),nil)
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
function tacLotteryListDialog:eventHandler(handler,fn,idx,cel)
   if fn=="numberOfCellsInTableView" then
        if self.list == nil then
            return 0
        end
        return SizeOfTable(self.list)
   elseif fn=="tableCellSizeForIndex" then
       local tmpSize=CCSizeMake(G_VisibleSizeWidth-20,self.cellHeight)
       return  tmpSize
   elseif fn=="tableCellAtIndex" then
        local num=SizeOfTable(self.list)
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
        backSprie:setContentSize(CCSize(G_VisibleSizeWidth-20,self.cellHeight-4))
        backSprie:setAnchorPoint(ccp(0.5,1))
        cell:addChild(backSprie)
        backSprie:setPosition(ccp((G_VisibleSizeWidth-20)/2,self.cellHeight))

        local maxNum = tacticalVoApi:getHelpPlaceCfg()
        if self.list and self.list[idx+1] then
            local userInfo = self.list[idx+1]
            local myFlag = false--是否是当前玩家的探宝列表
            if tonumber(userInfo.uid) == playerVoApi:getUid() then
                myFlag = true
            end
            local nameStr = userInfo.name
            local num = userInfo:getHelperNum()
            local timeStr = userInfo:getStStr()
            local taskQuality = userInfo:getTaskQuality()

            local btnStr = getlocal("tacLottery_helpBtn")
            if userInfo:checkIfHelped() == true then
                btnStr = getlocal("tacLottery_overBtn") 
            end
        
            local centerY = backSprie:getContentSize().height/2

            local sp = CCSprite:createWithSpriteFrameName("tender_cell_head_sign_"..taskQuality..".png")
            if sp then
                sp:setAnchorPoint(ccp(0,0.5))
                sp:setPosition(ccp(5,centerY))
                backSprie:addChild(sp)
            end

            local timeLabel=GetTTFLabel(timeStr,G_t5)
            timeLabel:setAnchorPoint(ccp(0.5,0.5))
            timeLabel:setPosition(110,centerY)
            backSprie:addChild(timeLabel)

            local nameLabel=GetTTFLabelWrap(nameStr,G_t4,CCSizeMake(300,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            nameLabel:setAnchorPoint(ccp(0.5,0.5))
            nameLabel:setPosition(backSprie:getContentSize().width * 0.5-30,centerY)
            backSprie:addChild(nameLabel)

            local numLabel=GetTTFLabel(num.."/"..maxNum,G_t5)
            numLabel:setAnchorPoint(ccp(0.5,0.5))
            numLabel:setPosition(backSprie:getContentSize().width* 0.5 + 150,centerY)
            backSprie:addChild(numLabel)

            --协助
            local function helpHandler(tag,object)
                if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                    if G_checkClickEnable()==false then
                        do
                            return
                        end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    self:showLottery(tag)
                end
            end
            local helpItem=GetButtonItem("aD_btn.png","aD_btnDown.png","aD_btnDown.png",helpHandler,idx+1,btnStr,G_t8)
            local helpMenu=CCMenu:createWithItem(helpItem)
            helpMenu:setPosition(ccp(backSprie:getContentSize().width-60,centerY))
            helpMenu:setTouchPriority(-(self.layerNum-1)*20-2)
            backSprie:addChild(helpMenu)
            if myFlag == true or (userInfo:checkIfHelped() == false and num >= maxNum) then
                helpItem:setEnabled(false)
            end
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
function tacLotteryListDialog:doUserHandler()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    local posY = G_VisibleSizeHeight-110

    local timeLabel=GetTTFLabel(getlocal("alliance_event_time"),G_t4)
    timeLabel:setAnchorPoint(ccp(0.5,0.5))
    timeLabel:setPosition(120, posY)
    self.bgLayer:addChild(timeLabel)

    local nameLabel=GetTTFLabel(getlocal("RankScene_name"),G_t4)
    nameLabel:setAnchorPoint(ccp(0.5,0.5))
    nameLabel:setPosition(G_VisibleSizeWidth * 0.5-30, posY)
    self.bgLayer:addChild(nameLabel)

    local numLabel=GetTTFLabel(getlocal("tacLottery_helper"),G_t4)
    numLabel:setAnchorPoint(ccp(0.5,0.5))
    numLabel:setPosition(G_VisibleSizeWidth* 0.5 + 150, posY)
    self.bgLayer:addChild(numLabel)
end


--点击了cell或cell上某个按钮
function tacLotteryListDialog:showLottery(tag)
    local selfAlliance=allianceVoApi:getSelfAlliance()
    if selfAlliance~=nil then    
        if self.list and self.list[tag] then
            tacticalVoApi:showLotteryHelpSDialogByInfo(self.list[tag],self,self.layerNum+1)
            -- local taskId = self.list[tag]:getTaskId()
            -- if taskId then
            --     tacticalVoApi:showLotteryHelpSDialog(taskId,self,self.layerNum+1)
            -- end
        end
    else
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceDomain_war_sign_no_alliance"),30)
        self:close()
    end
end


function tacLotteryListDialog:updateData()
    local function getHandler(list)
        self.list = list
        if self.list == nil or SizeOfTable(self.list) == 0 then
            self.noLb:setVisible(true)
        else
            self.noLb:setVisible(false)
        end
        if self~=nil and self.tv~=nil then
            self.tv:reloadData()
        end
    end
    tacticalVoApi:getLotteryList(getHandler)
end

function tacLotteryListDialog:dispose()
    G_rp("public/allianceDomain/allianceDomainImage2")

    self.list = nil
    self.cellHeight=nil
    self.noLb = nil
    self.tv = nil
    self=nil
end