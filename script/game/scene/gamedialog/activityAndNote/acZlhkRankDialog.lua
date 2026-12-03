--战略回馈排行主面板
acZlhkRankDialog=commonDialog:new()

function acZlhkRankDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.showList = nil
    self.score = 0
    self.rewardGetNum = 0
    self.showTs = nil

    self.titleBg=nil
    self.topBg=nil
    self.noRankLb = nil
    self.cellHeight=80
    return nc
end

function acZlhkRankDialog:resetTab()
    local index=0
    for k,v in pairs(self.allTabs) do
        local  tabBtnItem=v
        if index == 0 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width / 2 + 20, self.bgSize.height - tabBtnItem:getContentSize().height / 2 - 80)
        elseif index == 1 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width / 2 + 24 + tabBtnItem:getContentSize().width, self.bgSize.height - tabBtnItem:getContentSize().height / 2 - 80)
        end
        if index==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        index=index+1
    end
    
    local currentIntegral=GetTTFLabelWrap(getlocal("dailyAnswer_tab1_recentLabelNum",{0}),G_getLS(20,16),CCSizeMake(G_VisibleSizeWidth-120,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    local rankDescLb = GetTTFLabelWrap(getlocal("allianceDomain_war_rank_desc",{acZlhkVoApi:getScoreLimit()}),G_getLS(20,16),CCSizeMake(G_VisibleSizeWidth-120,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)

    self.topBg = LuaCCScale9Sprite:createWithSpriteFrameName("acZlhk_rankContentBg.png",CCRect(119,25,1,1),function()end)
    self.topBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-40,currentIntegral:getContentSize().height+rankDescLb:getContentSize().height + 50))
    self.topBg:setAnchorPoint(ccp(0.5,0))
    self.topBg:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-260))
    self.bgLayer:addChild(self.topBg)

    currentIntegral:setAnchorPoint(ccp(0,1))
    currentIntegral:setPosition(ccp(20,self.topBg:getContentSize().height-20))
    currentIntegral:setTag(11)
    self.topBg:addChild(currentIntegral)

    rankDescLb:setAnchorPoint(ccp(0,1))
    rankDescLb:setPosition(20,currentIntegral:getPositionY() - currentIntegral:getContentSize().height - 10)
    self.topBg:addChild(rankDescLb)


    local function showInfo()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local sd=smallDialog:new()
        local tabStr
        if self.version ~= nil and self.version == 1 then
            tabStr={"\n",getlocal("ac_zlhk_rank_tip3"),"\n",getlocal("ac_zlhk_rank_tip2",{acZlhkVoApi:getRankNumLimit(1),acZlhkVoApi:getScoreLimit()}),"\n",getlocal("ac_zlhk_rank_tip1"),"\n","\n"}
        elseif self.version and self.version > 1 then
            tabStr={"\n",getlocal("ac_zlhk_rank_tip3_v"..self.version),"\n",getlocal("ac_zlhk_rank_tip2_v"..self.version,{acZlhkVoApi:getRankNumLimit(1),acZlhkVoApi:getScoreLimit()}),"\n",getlocal("ac_zlhk_rank_tip1_v"..self.version),"\n","\n"}
        end
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil,nil,nil,true)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local infoItem = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfo,114,nil,nil)
    local infoBtn = CCMenu:createWithItem(infoItem)
    infoBtn:setPosition(self.topBg:getContentSize().width-55,self.topBg:getContentSize().height/2)
    infoBtn:setTouchPriority(-(self.layerNum-1)*20-3)
    self.topBg:addChild(infoBtn)
end

--设置对话框里的tableView
function acZlhkRankDialog:initTableView()
    self.noRankLb = GetTTFLabelWrap(getlocal("dimensionalWar_no_rank_show"),25,CCSizeMake(G_VisibleSizeWidth-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.noRankLb:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
    self.bgLayer:addChild(self.noRankLb)
    self.noRankLb:setVisible(false)

    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-40,self.bgLayer:getContentSize().height-280),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(20,120))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)
end

function acZlhkRankDialog:getDataByType(type)
    if type==nil then
        type=0
    end 
    local function rankingHandler(rankList,score,rewardGetNum)
        self.showList = rankList
        self.score = score
        if self.selectedTabIndex == 1 then
            self.rewardGetNum = rewardGetNum
        end
        self.showTs = G_getWeeTs(base.serverTime)
        if self.showList and SizeOfTable(self.showList) > 0 then
            self.noRankLb:setVisible(false)
        else
            self.noRankLb:setVisible(true)
        end
        self:doUserHandler()
        if self~=nil and self.tv~=nil then
            if self.selectedTabIndex == 0 then
                local currentIntegral = tolua.cast(self.topBg:getChildByTag(11),"CCLabelTTF")
                if currentIntegral then
                    currentIntegral:setString(getlocal("dailyAnswer_tab1_recentLabelNum",{self.score}))
                end
                self.topBg:setVisible(true)
            else
                self.topBg:setVisible(false)
            end
            self.tv:setViewSize(CCSizeMake(G_VisibleSizeWidth - 40,self.titleBg:getPositionY() - self.titleBg:getContentSize().height - 120))
            self.tv:reloadData()
        end
    end
    acZlhkVoApi:getRankData(type+1,rankingHandler)
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function acZlhkRankDialog:eventHandler(handler,fn,idx,cel)
   if fn=="numberOfCellsInTableView" then
        local num = 0
        if self.selectedTabIndex == 1 then
            num = 1
        end
        if self.showList then
           num = num + SizeOfTable(self.showList)
        end
        return num
   elseif fn=="tableCellSizeForIndex" then
       return  CCSizeMake(G_VisibleSizeWidth-40,self.cellHeight)
   elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()        
        local function cellClick1()
        end
        local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg1.png", CCRect(25, 25, 5, 5), cellClick1)
        backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-44,self.cellHeight))
        backSprie:ignoreAnchorPointForPosition(false)
        backSprie:setAnchorPoint(ccp(0.5,0))
        backSprie:setIsSallow(false)
        backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
        cell:addChild(backSprie)
        backSprie:setPosition(ccp((G_VisibleSizeWidth-40)/2,0))
        
        local centerX,centerY=backSprie:getContentSize().width/2,backSprie:getContentSize().height/2         
        local selfRank
        local rankData
        
        local rankStr=""
        local nameStr=""
        local levelStr=""
        local valueStr=""
        if self.selectedTabIndex == 0 then
            rankData=self.showList[idx+1]
            if rankData~=nil then
                rankStr=idx+1
                nameStr=rankData[3] or ""
                levelStr=rankData[4] or 0
                valueStr=rankData[2] or 0
            end
        else
            if idx==0 then
                local limit = acZlhkVoApi:getRankNumLimit(2)
                rankStr=limit.."+"
                local selfAlliance=allianceVoApi:getSelfAlliance()
                local aid=selfAlliance.aid                
                for k,v in pairs(self.showList) do
                    if v and tonumber(v[1]) == aid then
                        rankStr = k
                    end
                end
                nameStr=selfAlliance.name
                levelStr=selfAlliance.level
                valueStr=self.score
            else
                rankData=self.showList[idx]
                if rankData~=nil then
                    rankStr=idx
                    nameStr=rankData[3] or ""
                    levelStr=rankData[4] or 0
                    valueStr=rankData[2] or 0
                end
            end
        end

        if self.selectedTabIndex == 1 then
            local rankBar
            if idx == 0 then
                rankBar=CCSprite:createWithSpriteFrameName("acZlhk_my.png")
                rankBar:setScaleX(backSprie:getContentSize().width/rankBar:getContentSize().width)
                rankBar:setScaleY(backSprie:getContentSize().height/rankBar:getContentSize().height)
                rankBar:setAnchorPoint(ccp(0.5,0.5))
                rankBar:setPosition(ccp(centerX,centerY))
                backSprie:addChild(rankBar,1)
            else
                if tonumber(rankStr)==1 then
                    rankBar=CCSprite:createWithSpriteFrameName("acZlhk_rank1.png")
                elseif tonumber(rankStr)==2 then
                    rankBar=CCSprite:createWithSpriteFrameName("acZlhk_rank2.png")
                elseif tonumber(rankStr)==3 then
                    rankBar=CCSprite:createWithSpriteFrameName("acZlhk_rank3.png")
                end
                if rankBar then
                    rankBar:setAnchorPoint(ccp(0,0.5))
                    rankBar:setPosition(ccp(0,centerY))
                    backSprie:addChild(rankBar,1)
                end
            end
        else
            backSprie:setOpacity(0)
            local lineSp = LuaCCScale9Sprite:createWithSpriteFrameName("acZlhk_rankLine.png",CCRect(39, 1, 1, 1),function()end)
            lineSp:setContentSize(CCSizeMake(G_VisibleSizeWidth-40,lineSp:getContentSize().height))
            lineSp:setAnchorPoint(ccp(0,0))
            lineSp:setPosition(ccp(0,0))
            cell:addChild(lineSp)
        end
        local fontSize = G_getLS(20,18)
        local rankLabel=GetTTFLabel(rankStr,fontSize)
        rankLabel:setAnchorPoint(ccp(0.5,0.5))
        rankLabel:setPosition(centerX - 240,centerY)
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
            rankSp:setAnchorPoint(ccp(0.5,0.5))
            rankSp:setPosition(ccp(centerX - 240,centerY))
            backSprie:addChild(rankSp,3)
            rankLabel:setVisible(false)
        end

        local nameLabel=GetTTFLabel(nameStr,fontSize)
        nameLabel:setAnchorPoint(ccp(0.5,0.5))
        nameLabel:setPosition(centerX - 100,centerY)
        cell:addChild(nameLabel,2)

        local levelLabel=GetTTFLabel(getlocal("fightLevel",{levelStr}),fontSize)
        levelLabel:setAnchorPoint(ccp(0.5,0.5))
        levelLabel:setPosition(centerX+60,centerY)
        cell:addChild(levelLabel,2)

        local valueLabel=GetTTFLabel(FormatNumber(valueStr),fontSize)
        valueLabel:setAnchorPoint(ccp(0.5,0.5))
        valueLabel:setPosition(centerX+190,centerY)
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

--点击tab页签 idx:索引
function acZlhkRankDialog:tabClick(idx)
    PlayEffect(audioCfg.mouseClick)
    if idx == 1 and allianceVoApi:isHasAlliance()==false then
        -- 玩家没有军团
        local function gotoAlliancePanel( ... )
            activityAndNoteDialog:gotoAlliance(false)
        end
        smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("activity_fbReward_noAllianceTip"),nil,self.layerNum + 1, nil, gotoAlliancePanel)
        self:tabClickColor(0) 
        do return end
    end
    for k,v in pairs(self.allTabs) do
        if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
            self:getDataByType(idx)
        else
            v:setEnabled(true)
        end
    end
end

--用户处理特殊需求,没有可以不写此方法
function acZlhkRankDialog:doUserHandler()
    local vo=acZlhkVoApi:getAcVo()
    if vo and vo.version then
        self.version = vo.version
    end
    if self.version==7 then
        self.version=1
    elseif self.version==8 then
        self.version=4
    elseif self.version==9 then
        self.version=6
    end
    local height
    if self.selectedTabIndex == 0 then
        height = self.topBg:getPositionY() - 10
    else
        height = G_VisibleSizeHeight-170 
    end
    if self.titleBg == nil then
        self.titleBg = CCSprite:createWithSpriteFrameName("acZlhk_rankTitleBg.png")
        self.titleBg:setAnchorPoint(ccp(0.5,1))
        self.titleBg:setPosition(G_VisibleSizeWidth*0.5,height)
        self.bgLayer:addChild(self.titleBg)
        
        local widthSpace=16
        local textSize=G_getLS(20,18)
        local centerX,centerY = self.titleBg:getContentSize().width * 0.5,self.titleBg:getContentSize().height * 0.5
        local rankLabel=GetTTFLabel(self.selectedTabIndex==0 and getlocal("RankScene_rank") or getlocal("alliance_list_scene_alliance_name"),textSize)
        rankLabel:setAnchorPoint(ccp(0.5,0.5))
        rankLabel:setPosition(centerX - 240,centerY)
        self.titleBg:addChild(rankLabel)
        rankLabel:setColor(G_PropertyColor25)

        local nameLabel=GetTTFLabel(getlocal("RankScene_name"),textSize)
        nameLabel:setAnchorPoint(ccp(0.5,0.5))
        nameLabel:setPosition(centerX - 100,centerY)
        self.titleBg:addChild(nameLabel)
        nameLabel:setColor(G_PropertyColor25)
        nameLabel:setTag(1)

        local levelLabel=GetTTFLabel(getlocal("RankScene_level"),textSize)
        levelLabel:setAnchorPoint(ccp(0.5,0.5))
        levelLabel:setPosition(centerX + 60,centerY)
        self.titleBg:addChild(levelLabel)
        levelLabel:setColor(G_PropertyColor25)

        local valueLabel=GetTTFLabel(getlocal("ac_hljf_lab5"),textSize)
        valueLabel:setAnchorPoint(ccp(0.5,0.5))
        valueLabel:setPosition(centerX + 190,centerY)
        self.titleBg:addChild(valueLabel)
        valueLabel:setColor(G_PropertyColor25)
    else
        self.titleBg:setPositionY(height)
        local nameLabel = tolua.cast(self.titleBg:getChildByTag(1),"CCLabelTTF")
        if self.selectedTabIndex==0 then
            nameLabel:setString(getlocal("RankScene_name"))
        else
            nameLabel:setString(getlocal("alliance_list_scene_alliance_name"))
        end
    end
    
    local rewardState = acZlhkVoApi:getRankRewardState(self.selectedTabIndex + 1)
    local btnStr
    if rewardState == 2 then
        btnStr = getlocal("activity_hadReward")
    else
        btnStr = getlocal("newGiftsReward")
    end
    if self.rewardBtn == nil then
        local function getRewardBack()
            local tabBtnLabel=tolua.cast(self.rewardBtn:getChildByTag(12),"CCLabelTTF")
            tabBtnLabel:setString(getlocal("activity_hadReward"))
            self.rewardBtn:setEnabled(false)
        end

        local function getReward(tag,object)
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick,self.resetVolume)
            if self.selectedTabIndex == 1 and self.rewardGetNum >= acZlhkVoApi:getRewardGetLimit() then
                if self.version ~= nil and self.version == 1 then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_zlhk_rankRewardHadMax",{acZlhkVoApi:getRewardGetLimit()}),30)
                elseif self.version and self.version > 1 then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_zlhk_rankRewardHadMax_v"..self.version,{acZlhkVoApi:getRewardGetLimit()}),30)
                end
            else 
                --领取奖励
                acZlhkVoApi:getRankReward(self.selectedTabIndex+1,getRewardBack)
            end
        end        
        self.rewardBtn=GetButtonItem("alienArms_btnGold.png","alienArms_btnGold_Down.png","alienArms_btnGold_Down.png",getReward,11,btnStr,28,12)
        local rewardMenu=CCMenu:createWithItem(self.rewardBtn)
        rewardMenu:setPosition(ccp(G_VisibleSizeWidth/2,70))
        rewardMenu:setTouchPriority(-(self.layerNum-1)*20-8)
        self.bgLayer:addChild(rewardMenu)
    else
        local tabBtnLabel=tolua.cast(self.rewardBtn:getChildByTag(12),"CCLabelTTF")
        tabBtnLabel:setString(btnStr)
    end
    if rewardState == 1 then
        self.rewardBtn:setEnabled(true)
    else
        self.rewardBtn:setEnabled(false)
    end
end

function acZlhkDialog:tick()
    local vo=acZlhkVoApi:getAcVo()
    if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
        if self then
            self:close()
            do return end
        end
    elseif self.showTs and self.showTs < G_getWeeTs(base.serverTime) and base.serverTime > vo.et - 86400 then--跨天
        self.showTs = G_getWeeTs(base.serverTime)
        self:getDataByType(self.selectedTabIndex)
    end
end

function acZlhkRankDialog:dispose()
    self.showList = nil
    self.score = nil
    self.rewardGetNum = nil
    self.showTs = nil

    self.titleBg=nil
    self.topBg=nil
    self.noRankLb = nil
    self.cellHeight=nil
    self=nil
end