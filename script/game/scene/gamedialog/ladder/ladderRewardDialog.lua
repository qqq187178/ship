--天梯奖励面板
ladderRewardDialog=commonDialog:new()
function ladderRewardDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.subTabType=10
    nc.subTab1Layer=nil
    nc.subTab2Layer=nil


    G_ap("public/killRace/killRaceImage")
    return nc
end

function ladderRewardDialog:switchSubTab(subTabType)
    PlayEffect(audioCfg.mouseClick)
    for k,v in pairs(self.allTabs) do
        if v:getTag()==subTabType then
            v:setEnabled(false)
            local label = tolua.cast(v:getChildByTag(101),"CCLabelTTF") 
            if label then
                label:setColor(ccc3(283,247,255))
            end
        else
            v:setEnabled(true)
            local label = tolua.cast(v:getChildByTag(101),"CCLabelTTF") 
            if label then
                label:setColor(ccc3(112,148,163))
            end
        end
    end
    self.subTabType=subTabType
    if subTabType==10 then
        if self.subTab2Layer then
            self.subTab2Layer:setPosition(ccp(99999,0))
            self.subTab2Layer:setVisible(false)
        end
        if self.subTab1Layer==nil then
            self.subTab1Layer=self:showTableView(subTabType)
        else
            self.subTab1Layer:setPosition(getCenterPoint(self.bgLayer))
            self.subTab1Layer:setVisible(true)
        end
    elseif  subTabType==11 then
        if self.subTab1Layer then
            self.subTab1Layer:setPosition(ccp(99999,0))
            self.subTab1Layer:setVisible(false)
        end
        if self.subTab2Layer==nil then
            local function openTab2()
                self.subTab2Layer=self:showTableView(subTabType)
            end
            local function callbackHandler(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    if sData and sData.data and sData.data.ladder then
                        ladderVoApi:formatData(sData.data.ladder)
                        ladderVoApi.lastRequestTime2=base.serverTime
                    end
                    openTab2()
                end
            end
            if (ladderVoApi:getAllianceLadderList()==nil and ladderVoApi:checkIfNeedRequestByNoData()) or ladderVoApi:checkIfNeedRequestData(2)==true then
                local isCountScore=ladderVoApi:ifCountingScore()
                if isCountScore==false then
                    local expiration_time,isShowRank = ladderVoApi:getLadderEndTime()
                    if isShowRank==true then
                        socketHelper:getLadderRank(2,callbackHandler)
                    else
                        openTab2()        
                    end
                else
                    openTab2()    
                end
            else
                openTab2()
            end
            
        else
            self.subTab2Layer:setPosition(getCenterPoint(self.bgLayer))
            self.subTab2Layer:setVisible(true)
        end
    end
end

function ladderRewardDialog:doUserHandler()

    self.panelLineBg:setContentSize(CCSizeMake(self.panelLineBg:getContentSize().width,G_VisibleSizeHeight-100-100-60))
    self.panelLineBg:setAnchorPoint(ccp(0.5,1))
    self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-95))

    self.allTabs = {}
    
    local tbArr={getlocal("ladderRank_title1"),getlocal("ladderRank_title2")}
    local itemArr = CCArray:create()
    for k,v in pairs(tbArr) do

        local function tabSubClick(tag)
            return self:switchSubTab(tag)
        end
        local tabBtnItem = CCMenuItemImage:create("ladder_tab_btn.png","ladder_tab_btn_down.png","ladder_tab_btn_down.png")
        tabBtnItem:setAnchorPoint(CCPointMake(0.5,0.5))
        tabBtnItem:registerScriptTapHandler(tabSubClick)
        tabBtnItem:setTag(9+k)
        tabBtnItem:setPosition(ccp(tabBtnItem:getContentSize().width*(0.5+(k-1)),56.5))
        self.allTabs[k]=tabBtnItem

        local lb=GetTTFLabelWrap(v,20,CCSizeMake(tabBtnItem:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        lb:setPosition(CCPointMake(tabBtnItem:getContentSize().width/2,tabBtnItem:getContentSize().height/2))
        lb:setColor(ccc3(283,247,255))
        lb:setTag(101)
        tabBtnItem:addChild(lb)

        itemArr:addObject(tabBtnItem)
    end
    local tabBtn = CCMenu:createWithArray(itemArr)
    tabBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    tabBtn:setPosition(0,0)
    self.bgLayer:addChild(tabBtn,3)

    self:switchSubTab(10)
end

function ladderRewardDialog:showTableView(subTabType)
    local topBgH = 180
    local topBgW = self.bgLayer:getContentSize().width-28
    local topY = self.bgLayer:getContentSize().height-100
    local tvH = topY-topBgH/2-245
    local tvY = 85
    local containerSp=CCSprite:create()
    containerSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width,self.bgLayer:getContentSize().height))
    containerSp:setAnchorPoint(ccp(0.5,0.5))
    containerSp:setPosition(getCenterPoint(self.bgLayer))
    self.bgLayer:addChild(containerSp)

    local topBg = CCSprite:create()
    topBg:setContentSize(CCSizeMake(topBgW-20,topBgH))
    containerSp:addChild(topBg)
    topBg:setAnchorPoint(ccp(0.5,1))
    topBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,topY))
    topBg:setOpacity(0)

    local timeTitleLb=GetTTFLabel(getlocal("send_reward_time").."：",22)
    timeTitleLb:setAnchorPoint(ccp(0,0.5))
    timeTitleLb:setPosition(ccp(11,topBgH-25))
    topBg:addChild(timeTitleLb)
    timeTitleLb:setColor(ccc3(140,221,255))

    local expiration_time,isShowRank = ladderVoApi:getLadderEndTime()
    if ladderVoApi:getLadderEndTime()==0 then
        expiration_time=getlocal("ladder_season_endtime")
    end
    local timeLb=GetTTFLabelWrap(expiration_time,22,CCSizeMake(topBgW-timeTitleLb:getContentSize().width,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    timeLb:setAnchorPoint(ccp(0,0.5))
    timeLb:setPosition(ccp(timeTitleLb:getPositionX()+timeTitleLb:getContentSize().width,timeTitleLb:getPositionY()))
    topBg:addChild(timeLb)

    local rewardDescStr1 = getlocal("ladder_reward_desc3")
    local rewardDescStr5 = ""
    if subTabType==11 then
        rewardDescStr1 = getlocal("ladder_reward_desc4")
        rewardDescStr5 = getlocal("ladder_reward_desc5")
    end
    local rewardDescLb1=GetTTFLabelWrap(rewardDescStr1,22,CCSizeMake(topBgW-20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    rewardDescLb1:setPosition(ccp(11,timeLb:getPositionY()-timeLb:getContentSize().height/2-5))
    rewardDescLb1:setAnchorPoint(ccp(0,1))
    topBg:addChild(rewardDescLb1)

    local rankPosY = topBg:getPositionY() - topBg:getContentSize().height + rewardDescLb1:getPositionY()-rewardDescLb1:getContentSize().height

    if rewardDescStr5~="" then
        local rewardDescLb2=GetTTFLabelWrap(rewardDescStr5,22,CCSizeMake(topBgW-20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        rewardDescLb2:setAnchorPoint(ccp(0,1))
        topBg:addChild(rewardDescLb2)
        rewardDescLb2:setColor(G_ColorRed)
        -- rewardDescLb1:setPosition(ccp(20,(topBgH-55+rewardDescLb2:getContentSize().height)/2))
        rewardDescLb2:setPosition(ccp(11,rewardDescLb1:getPositionY()-rewardDescLb1:getContentSize().height-5))
    
        rankPosY = topBg:getPositionY() - topBg:getContentSize().height + rewardDescLb2:getPositionY()-rewardDescLb2:getContentSize().height
    end

    local totalScore,score1,score2,score3,score4,myRank = ladderVoApi:getMyselfInfo()
    if subTabType==11 then
        totalScore,score1,score2,score3,score4,myRank = ladderVoApi:getMyAllianceInfo()
    end
    self.myRank=myRank
    local rankParamStr,reward = ladderVoApi:getRankDistrict(myRank,subTabType)
    if isShowRank==false then
        rankParamStr=getlocal("ladderRank_noRank")
    end
    local rewardStr = getlocal("ladder_reward_desc1",{rankParamStr})
    local rankRewardLb = GetTTFLabelWrap(rewardStr,22,CCSizeMake(topBgW-20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    rankRewardLb:setPosition(ccp(35,rankPosY-5))
    rankRewardLb:setAnchorPoint(ccp(0,1))    
    containerSp:addChild(rankRewardLb)

    local rankRewardBg =LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_item_bg.png",CCRect(25, 25, 5, 5),function()end)
    -- rankRewardBg:setContentSize(CCSizeMake(cellWidth-10, self.normalHeight-6))
    rankRewardBg:setAnchorPoint(ccp(0.5,1))
    rankRewardBg:setPosition(ccp(G_VisibleSizeWidth/2,rankRewardLb:getPositionY()-rankRewardLb:getContentSize().height-8))
    containerSp:addChild(rankRewardBg,1)

    tvH = rankRewardBg:getPositionY()-rankRewardBg:getContentSize().height-100-60-10

    if myRank==0 or isShowRank==false then
        local noDataDescLb=getlocal("ladder_hof_desc2")
        noDataDescLb=GetTTFLabelWrap(noDataDescLb,23,CCSizeMake(topBgW-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        noDataDescLb:setPosition(ccp(rankRewardBg:getContentSize().width/2,rankRewardBg:getContentSize().height/2))
        noDataDescLb:setColor(G_ColorGray)
        rankRewardBg:addChild(noDataDescLb)
    end
    
    local iconX = 0
    local iconW = 80
    local award = FormatItem(reward)
    local rewardNum = SizeOfTable(award)
    if award and rewardNum>0 and isShowRank==true then
        local index = 1
        for k,v in pairs(award) do
            iconX=rankRewardBg:getContentSize().width/2+(index-(rewardNum+1)/2)*(iconW+10)
            local icon = G_getItemIcon(v, iconW, true, self.layerNum)
            icon:setTouchPriority(-(self.layerNum-1)*20-3)
            icon:setPosition(ccp(iconX,rankRewardBg:getContentSize().height/2))
            rankRewardBg:addChild(icon,1)
            index=index+1

            local numLb=GetTTFLabel("x"..v.num,20)
            numLb:setAnchorPoint(ccp(1,0))
            numLb:setPosition(ccp(icon:getContentSize().width-15,10))
            icon:addChild(numLb)
        end
    end

    self["rewardCfg"..self.subTabType]=ladderVoApi:getRankRewardCfg(subTabType)
    local function callBack(...)
       return self:eventHandler(...)
    end

    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(topBgW,tvH-10-50),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(ccp(20,100+60+13))
    containerSp:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(50)

    local rewardTitleBg = CCSprite:createWithSpriteFrameName("killRace_header_bg_2.png")
    rewardTitleBg:setAnchorPoint(ccp(0.5,0))
    rewardTitleBg:setPosition(ccp(G_VisibleSizeWidth/2,100+60+15+tvH-10-50+5))
    containerSp:addChild(rewardTitleBg)

    local rewardListLb = GetTTFLabelWrap(getlocal("ladder_reward_list"),22,CCSizeMake(rewardTitleBg:getContentSize().width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    rewardListLb:setPosition(ccp(rewardTitleBg:getContentSize().width/2,rewardTitleBg:getContentSize().height/2))
    rewardTitleBg:addChild(rewardListLb)

    local descLb=GetTTFLabelWrap(getlocal("ladder_reward_desc2"),20,CCSizeMake(G_VisibleSizeWidth-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    descLb:setPosition(ccp(G_VisibleSizeWidth/2,100+30))
    descLb:setAnchorPoint(ccp(0.5,0.5))
    containerSp:addChild(descLb)
    descLb:setColor(G_ColorRed)

    local function closeCallBack()
        self:close()
    end
    G_addBottomBackBtn(self.bgLayer,closeCallBack,2,-(self.layerNum-1)*20-5)

    return containerSp
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function ladderRewardDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        local rewardNum = 0
        if self["rewardCfg"..self.subTabType] then
            rewardNum = SizeOfTable(self["rewardCfg"..self.subTabType])
        end
        return rewardNum
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize=CCSizeMake(self.bgLayer:getContentSize().width-40,100)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local iconY = 50
        local reward = self["rewardCfg"..self.subTabType][idx+1].reward
        local award = FormatItem(reward)
        local rewardNum = SizeOfTable(award)
        if (idx+1)<3 then
            local rankSp
            if tonumber(idx+1)==1 then
                rankSp=CCSprite:createWithSpriteFrameName("top1.png")
            elseif tonumber(idx+1)==2 then
                rankSp=CCSprite:createWithSpriteFrameName("top2.png")
            elseif tonumber(idx+1)==3 then
                rankSp=CCSprite:createWithSpriteFrameName("top3.png")
            end
            if rankSp then
                rankSp:setPosition(ccp(160,iconY))
                cell:addChild(rankSp,1)
            end
        else
            local rankStr = getlocal("rankOne",{ladderVoApi:getRankDistrickByIndix((idx+1),self.subTabType)})
            local rankLb=GetTTFLabelWrap(rankStr,22,CCSizeMake(300,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            rankLb:setPosition(ccp(160,iconY))
            cell:addChild(rankLb)
        end
        
        local iconX = 0
        local iconW = 80
        for i=1,rewardNum do
            local item = award[i]
            if item then
                iconX=400+(i-1)*(iconW+10)
                local icon = G_getItemIcon(item, iconW, true, self.layerNum)
                icon:setTouchPriority(-(self.layerNum-1)*20-3)
                icon:setPosition(ccp(iconX,iconY))
                cell:addChild(icon,1)

                local numLb=GetTTFLabel("x"..item.num,20)
                numLb:setAnchorPoint(ccp(1,0))
                numLb:setPosition(ccp(icon:getContentSize().width-15,10))
                icon:addChild(numLb)
            end
        end

        local lineSp =LuaCCScale9Sprite:createWithSpriteFrameName("ladder_rank_cell_line.png",CCRect(39, 1, 1, 1),function()end)
        lineSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-55,lineSp:getContentSize().height))
        lineSp:setAnchorPoint(ccp(0.5,0))
        lineSp:setPosition(ccp((self.bgLayer:getContentSize().width-40)/2,0))
        cell:addChild(lineSp,1)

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

--设置对话框里的tableView
function ladderRewardDialog:initTableView()
end

function ladderRewardDialog:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self.subTabType=10
    self.subTab1Layer=nil
    self.subTab2Layer=nil

    G_rp("public/killRace/killRaceImage")
end