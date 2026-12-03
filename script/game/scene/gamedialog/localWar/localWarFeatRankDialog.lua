localWarFeatRankDialog={}

function localWarFeatRankDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer=nil
    self.layerNum=nil
    self.tv1=nil
    self.tv2=nil
    self.cellHeight=100
    self.selectedTabIndex=0
    self.page={1,1}
    self.noRankLb=nil
    G_ap("public/acXrdz/acXrdz")
    return nc
end

function localWarFeatRankDialog:init(layerNum)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self:resetTab()
    self:doUserHandler()

    self.noRankLb=GetTTFLabelWrap(getlocal("local_war_feat_no_rank"),G_t5,CCSizeMake(self.bgLayer:getContentSize().width-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.noRankLb:setAnchorPoint(ccp(0.5,0.5))
    -- self.noRankLb:setColor(G_ColorYellowPro)
    self.noRankLb:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height/2))
    self.bgLayer:addChild(self.noRankLb)
    self.noRankLb:setVisible(false)

    local function callback()
        self:initTableView1()
        self:refresh()
    end
    localWarVoApi:updateRankList(1,1,callback)
    return self.bgLayer
end


--设置或修改每个Tab页签
function localWarFeatRankDialog:resetTab()
    self.allTabs={getlocal("local_war_all"),getlocal("local_war_alliance_feat_own")}
    self:initTab(self.allTabs)
    local index=0
    self.selectedTabIndex=0
    self.tabY = 0
    for k,v in pairs(self.allTabs) do
         local  tabBtnItem=v
         self.tabY = G_SH-tabBtnItem:getContentSize().height/2-165
         if index==0 then
            tabBtnItem:setPosition(70,self.tabY)
         elseif index==1 then
            tabBtnItem:setPosition(170,self.tabY)
         end
         if index==self.selectedTabIndex then
             tabBtnItem:setEnabled(false)
         end
         index=index+1
         local tabBtnLabel=tolua.cast(tabBtnItem:getChildByTag(31),"CCLabelTTF")
        tabBtnLabel:setFontSize(20)
    end
end

function localWarFeatRankDialog:initTab(tabTb)
   local tabBtn=CCMenu:create()
   local tabIndex=0
   local tabBtnItem;
   if tabTb~=nil then
       for k,v in pairs(tabTb) do
            local tabPicName,tabPicNameDown = "localWarNew_tab2.png","localWarNew_tab1.png"
           tabBtnItem = CCMenuItemImage:create(tabPicName, tabPicNameDown,tabPicNameDown)
           
           tabBtnItem:setAnchorPoint(CCPointMake(0.5,0.5))

           local function tabClick(idx)
               return self:tabClick(idx)
           end
           tabBtnItem:registerScriptTapHandler(tabClick)
           
           local lb=GetTTFLabel(v,G_t6)
           lb:setPosition(CCPointMake(tabBtnItem:getContentSize().width/2,tabBtnItem:getContentSize().height/2))
           tabBtnItem:addChild(lb)
           lb:setTag(31)
           
           
            local numHeight=25
            local iconWidth=36
            local iconHeight=36
            local newsNumLabel = GetTTFLabel("0",G_t5)
            newsNumLabel:setPosition(ccp(newsNumLabel:getContentSize().width/2+5,iconHeight/2))
            newsNumLabel:setTag(11)
            local capInSet1 = CCRect(17, 17, 1, 1)
            local function touchClick()
            end
            local newsIcon =LuaCCScale9Sprite:createWithSpriteFrameName("NumBg.png",capInSet1,touchClick)
            if newsNumLabel:getContentSize().width+10>iconWidth then
                iconWidth=newsNumLabel:getContentSize().width+10
            end
            newsIcon:setContentSize(CCSizeMake(iconWidth,iconHeight))
            newsIcon:ignoreAnchorPointForPosition(false)
            newsIcon:setAnchorPoint(CCPointMake(1,0.5))
            newsIcon:setPosition(ccp(tabBtnItem:getContentSize().width-2+15,tabBtnItem:getContentSize().height))
            newsIcon:addChild(newsNumLabel,1)
            newsIcon:setTag(10)
            newsIcon:setVisible(false)
            tabBtnItem:addChild(newsIcon,2)
           
           --local lockSp=CCSprite:createWithSpriteFrameName("LockIconCheckPoint.png")
           local lockSp=CCSprite:createWithSpriteFrameName("LockIcon.png")
           lockSp:setAnchorPoint(CCPointMake(0,0.5))
           lockSp:setPosition(ccp(10,tabBtnItem:getContentSize().height/2))
           lockSp:setScaleX(0.7)
           lockSp:setScaleY(0.7)
           tabBtnItem:addChild(lockSp,3)
           lockSp:setTag(30)
           lockSp:setVisible(false)
            
           self.allTabs[k]=tabBtnItem
           tabBtn:addChild(tabBtnItem)
           tabBtn:setTouchPriority(-(self.layerNum-1)*20-4)
           tabBtnItem:setTag(tabIndex)

           tabIndex=tabIndex+1
       end
   end
   tabBtn:setPosition(0,0)
   self.bgLayer:addChild(tabBtn,2)
end

function localWarFeatRankDialog:doUserHandler()
    G_addSp(self.bgLayer, ccp(19, self.tabY), "localWarNew_tabBkg.png", {anchorCcp=ccp(0, 0.5), childNum=0})
    local topBkg = G_addScale9Sp(self.bgLayer,ccp(10,G_SH-200),"grayAlphaCommonBG.png",CCRect(0,0,0,0),CCSizeMake(620,40),{anchorCcp=ccp(0,1)})
    G_addLb(topBkg,ccp(80,G_getH(topBkg)*0.5),getlocal("RankScene_rank"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    G_addLb(topBkg,ccp(80+150,G_getH(topBkg)*0.5),getlocal("RankScene_name"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    G_addLb(topBkg,ccp(80+150*2+20,G_getH(topBkg)*0.5),getlocal("RankScene_power"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    G_addLb(topBkg,ccp(80+150*3,G_getH(topBkg)*0.5),getlocal("local_war_alliance_feat"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})

    G_addWrapLb(self.bgLayer, ccp(20,50), getlocal("local_war_office_no_change"), G_getLS(20,18), G_SW-40, {anchorCcp=ccp(0, 0.5), lbType="center", fColor=ccc3(227,139,105)})

    local function rewardTip(...)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local tabStr={"\n",getlocal("local_war_feat_desc_2"),getlocal("local_war_feat_desc",{localWarCfg.winRate,localWarCfg.loseRate,localWarCfg.winAllianceRate,localWarCfg.occupyRate}),"\n"}
        local tabColor={nil,G_ColorRed,nil,nil}
        local td=smallDialog:new()
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,G_t5,tabColor)
        sceneGame:addChild(dialog,self.layerNum+1) 
    end
    local descItem=GetButtonItem("new_info_btn.png","new_info_btn.png","new_info_btn.png",rewardTip,3,nil,0)
    descItem:setAnchorPoint(ccp(1, 1))
    local descMenu=CCMenu:createWithItem(descItem)
    descMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    descMenu:setPosition(G_SW-20, G_SH-150)
    self.bgLayer:addChild(descMenu)
end

function localWarFeatRankDialog:initTableView1()
    local function callBack(...)
        return self:eventHandler1(...)
    end
    local hd=LuaEventHandler:createHandler(callBack)
    self.tv1=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW,G_SH-260-80),nil)
    self.bgLayer:addChild(self.tv1)
    self.tv1:setAnchorPoint(ccp(0,0))
    self.tv1:setPosition(0, 80)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv1:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv1:setMaxDisToBottomOrTop(80)
end
function localWarFeatRankDialog:initTableView2()
    local function callBack(...)
        return self:eventHandler2(...)
    end
    local hd=LuaEventHandler:createHandler(callBack)
    self.tv2=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW,G_SH-260-80),nil)
    self.bgLayer:addChild(self.tv2)
    self.tv2:setAnchorPoint(ccp(0,0))
    self.tv2:setPosition(0, 80)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv2:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv2:setMaxDisToBottomOrTop(80)
end

function localWarFeatRankDialog:eventHandler1(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        local featRank=localWarVoApi:getFeatRank(self.selectedTabIndex+1)
        return SizeOfTable(featRank)
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(G_SW,self.cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local featRank=localWarVoApi:getFeatRank(self.selectedTabIndex+1)
        local num=SizeOfTable(featRank)
        local hasMore=localWarVoApi:getHasMoreRankNum(self.selectedTabIndex+1)
        local rect = CCRect(0, 0, 50, 50);
        local capInSet = CCRect(40, 40, 10, 10);
        local capInSetNew=CCRect(20, 20, 10, 10)
        local backSprie
        if hasMore and idx+1==num then
            local function cellClick(hd,fn,idx)
                self:cellClick(idx)
            end
            backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("ItemBtnMore.png",capInSetNew,cellClick)
            backSprie:setContentSize(CCSizeMake(G_SW-20, self.cellHeight))
            backSprie:ignoreAnchorPointForPosition(false)
            backSprie:setAnchorPoint(ccp(0,0))
            backSprie:setIsSallow(false)
            backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
            backSprie:setTag(idx+1)
            cell:addChild(backSprie,1)
            
            local moreLabel=GetTTFLabel(getlocal("showMore"),G_t5)
            moreLabel:setPosition(getCenterPoint(backSprie))
            backSprie:addChild(moreLabel,2)
            
            do return cell end
        end
        
        local function cellClick1(hd,fn,idx)
        end
        if idx==0 then
            backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("ac_xrdz_rankBg1.png",capInSetNew,cellClick1)
        elseif idx==1 then
            backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("ac_xrdz_rankBg2.png",capInSetNew,cellClick1)
        elseif idx==2 then
            backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("ac_xrdz_rankBg3.png",capInSetNew,cellClick1)
        else
            backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("ac_xrdz_rankBg.png",capInSet,cellClick1)
        end
        backSprie:setContentSize(CCSizeMake(G_SW-20, self.cellHeight-4))
        backSprie:ignoreAnchorPointForPosition(false)
        backSprie:setAnchorPoint(ccp(0,1))
        backSprie:setPosition(10, self.cellHeight)
        backSprie:setIsSallow(false)
        backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
        cell:addChild(backSprie,1)
        
        local height=backSprie:getContentSize().height/2
        local widthSpace=90
        
        local selfRank
        local rankData

        local rankStr=""
        local nameStr=""
        local powerStr=0
        local valueStr=0
        if featRank and featRank[idx+1] then
            rankData=featRank[idx+1]
            if rankData~=nil then
                rankStr=rankData.rank
                nameStr=rankData.name
                powerStr=rankData.power
                valueStr=rankData.point
            end
        end
        
        local rankLabel=GetTTFLabel(rankStr,G_t6)
        rankLabel:setPosition(widthSpace,height)
        cell:addChild(rankLabel,2)
        
        local rankSp
        if tonumber(rankStr)==1 then
            rankSp=CCSprite:createWithSpriteFrameName("top1.png")
        elseif tonumber(rankStr)==2 then
            rankSp=CCSprite:createWithSpriteFrameName("top2.png")
        elseif tonumber(rankStr)==3 then
            rankSp=CCSprite:createWithSpriteFrameName("top3.png")
        end
        if rankSp then
            rankSp:setAnchorPoint(ccp(0.5, 0.5))
            rankSp:setPosition(ccp(widthSpace,height))
            backSprie:addChild(rankSp,3)
            rankLabel:setVisible(false)
        end

        local nameLabel=GetTTFLabel(nameStr,G_t6)
        nameLabel:setPosition(widthSpace+150,height)
        cell:addChild(nameLabel,2)

        local powerLabel=GetTTFLabel(FormatNumber(powerStr),G_t6)
        powerLabel:setPosition(widthSpace+150*2+20,height)
        cell:addChild(powerLabel,2)

        local valueLabel=GetTTFLabel(FormatNumber(valueStr),G_t6)
        valueLabel:setPosition(widthSpace+150*3,height)
        cell:addChild(valueLabel,2)

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end

function localWarFeatRankDialog:eventHandler2(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        local featRank=localWarVoApi:getFeatRank(self.selectedTabIndex+1)
        return SizeOfTable(featRank)
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(G_SW,self.cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local featRank=localWarVoApi:getFeatRank(self.selectedTabIndex+1)
        local num=SizeOfTable(featRank)
        
        local hasMore=localWarVoApi:getHasMoreRankNum(self.selectedTabIndex+1)
        local rect = CCRect(0, 0, 50, 50);
        local capInSet = CCRect(40, 40, 10, 10);
        local capInSetNew=CCRect(20, 20, 10, 10)
        local backSprie
        if hasMore and idx+1==num then
            local function cellClick(hd,fn,idx)
                self:cellClick(idx)
            end
            backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("ItemBtnMore.png",capInSetNew,cellClick)
            backSprie:setContentSize(CCSizeMake(G_SW-20, self.cellHeight))
            backSprie:ignoreAnchorPointForPosition(false)
            backSprie:setAnchorPoint(ccp(0,0))
            backSprie:setPosition(10, self.cellHeight)
            backSprie:setIsSallow(false)
            backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
            backSprie:setTag(idx+1)
            cell:addChild(backSprie,1)
            
            local moreLabel=GetTTFLabel(getlocal("showMore"),G_t5)
            moreLabel:setPosition(getCenterPoint(backSprie))
            backSprie:addChild(moreLabel,2)
            
            do return cell end
        end
        
        local function cellClick1(hd,fn,idx)
        end
        if idx==0 then
            backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("ac_xrdz_rankBg1.png",capInSetNew,cellClick1)
        elseif idx==1 then
            backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("ac_xrdz_rankBg2.png",capInSetNew,cellClick1)
        elseif idx==2 then
            backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("ac_xrdz_rankBg3.png",capInSetNew,cellClick1)
        else
            backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("ac_xrdz_rankBg.png",capInSet,cellClick1)
        end
        backSprie:setContentSize(CCSizeMake(G_SW-20, self.cellHeight-4))
        backSprie:ignoreAnchorPointForPosition(false)
        backSprie:setAnchorPoint(ccp(0,1))
        backSprie:setIsSallow(false)
        backSprie:setPosition(10, self.cellHeight)
        backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
        cell:addChild(backSprie,1)
        
        local height=backSprie:getContentSize().height/2
        local widthSpace=90
        
        local selfRank
        local rankData

        local rankStr=""
        local nameStr=""
        local powerStr=0 
        local valueStr=0
        if featRank and featRank[idx+1] then
            rankData=featRank[idx+1]
            if rankData~=nil then
                rankStr=rankData.rank
                nameStr=rankData.name
                powerStr=rankData.power
                valueStr=rankData.point
            end
        end
        
        local rankLabel=GetTTFLabel(rankStr,G_t6)
        rankLabel:setPosition(widthSpace,height)
        cell:addChild(rankLabel,2)
        
        local rankSp
        if tonumber(rankStr)==1 then
            rankSp=CCSprite:createWithSpriteFrameName("top1.png")
        elseif tonumber(rankStr)==2 then
            rankSp=CCSprite:createWithSpriteFrameName("top2.png")
        elseif tonumber(rankStr)==3 then
            rankSp=CCSprite:createWithSpriteFrameName("top3.png")
        end
        if rankSp then
            rankSp:setPosition(ccp(widthSpace,height))
            backSprie:addChild(rankSp,3)
            rankLabel:setVisible(false)
        end

        local nameLabel=GetTTFLabel(nameStr,G_t6)
        nameLabel:setPosition(widthSpace+150,height)
        cell:addChild(nameLabel,2)

        local powerLabel=GetTTFLabel(FormatNumber(powerStr),G_t6)
        powerLabel:setPosition(widthSpace+150*2+20,height)
        cell:addChild(powerLabel,2)

        local valueLabel=GetTTFLabel(FormatNumber(valueStr),G_t6)
        valueLabel:setPosition(widthSpace+150*3,height)
        cell:addChild(valueLabel,2)

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end

--点击了cell或cell上某个按钮
function localWarFeatRankDialog:cellClick(idx)
    local tableView
    if self.selectedTabIndex+1==1 then
        tableView=self.tv1
    else
        tableView=self.tv2
    end
    if tableView and tableView:getScrollEnable()==true and tableView:getIsScrolled()==false then
        local rData=localWarVoApi:getFeatRank(self.selectedTabIndex+1)
        local hasMore=localWarVoApi:getHasMoreRankNum(self.selectedTabIndex+1)
        local num=SizeOfTable(rData)
        if hasMore and tostring(idx)==tostring(num) then
            PlayEffect(audioCfg.mouseClick)
            local function rankingHandler()
                local nowRData=localWarVoApi:getFeatRank(self.selectedTabIndex+1)
                local nowNum=SizeOfTable(nowRData)
                local nextHasMore=localWarVoApi:getHasMoreRankNum(self.selectedTabIndex+1)
                local recordPoint = tableView:getRecordPoint()
                tableView:reloadData()
                if nextHasMore then
                    recordPoint.y=(num-nowNum)*self.cellHeight+recordPoint.y
                else
                    recordPoint.y=(num-nowNum+1)*self.cellHeight+recordPoint.y
                end
                tableView:recoverToRecordPoint(recordPoint)
                self.page[self.selectedTabIndex+1]=self.page[self.selectedTabIndex+1]+1
            end
            local page=self.page[self.selectedTabIndex+1]+1
            localWarVoApi:updateRankList(self.selectedTabIndex+1,page,rankingHandler)
        end
    end
end

function localWarFeatRankDialog:tabClick(idx)
    PlayEffect(audioCfg.mouseClick)
    for k,v in pairs(self.allTabs) do
        if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
        else
            v:setEnabled(true)
        end
    end

    if idx==1 then
        if self.tv2==nil then
            local function callback()
                self:initTableView2()
                self.tv2:setVisible(true)
                self.tv2:setPositionX(0)
                self:refresh()
            end
            localWarVoApi:updateRankList(2,1,callback)
        else
            self.tv2:setVisible(true)
            self.tv2:setPositionX(0)
        end
        if self.tv1 then
            self.tv1:setVisible(false)
            self.tv1:setPositionX(99999)
        end
    else
        if self.tv1 then
            self.tv1:setVisible(true)
            self.tv1:setPositionX(0)
        end
        if self.tv2 then
            self.tv2:setVisible(false)
            self.tv2:setPositionX(99999)
        end
    end
    self:refresh()
end

function localWarFeatRankDialog:refresh()
    if self and self.noRankLb then
        local featRank=localWarVoApi:getFeatRank(self.selectedTabIndex+1)
        if featRank and SizeOfTable(featRank)>0 then
            self.noRankLb:setVisible(false)
        else
            self.noRankLb:setVisible(true)
        end
    end
end

function localWarFeatRankDialog:tick()
   
end

function localWarFeatRankDialog:dispose()
    G_rp("public/acXrdz/acXrdz")
    self.bgLayer=nil
    self.layerNum=nil
    self.tv1=nil
    self.tv2=nil
    self.selectedTabIndex=0
    self.page={1,1}
    self.noRankLb=nil
end
