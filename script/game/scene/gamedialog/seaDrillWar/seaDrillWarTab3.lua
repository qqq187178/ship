seaDrillWarTab3 = commonDialog:new()

function seaDrillWarTab3:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc    
end

function seaDrillWarTab3:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()

    return self.bgLayer
end

function seaDrillWarTab3:initTableView()
    self.curTab = 1

    local btnStrTb = {
        {tabText = getlocal("alliance_war_personal")},
        {tabText = getlocal("alliance_list_scene_name")},
    }

    local tabCb = function(idx)
        self.curTab = idx
        self:changeTab()
    end
    local multiTab = G_createMultiTabbed(btnStrTb, tabCb, "tabBtnBig.png", "tabBtnBig_Selected.png", 5,22,{col1=ccc3(183,247,255),col2=ccc3(112,148,163)})
    multiTab:setTabTouchPriority(-(self.layerNum - 1) * 20 - 4)
    multiTab:setTabPosition(18, G_SH - 210)
    multiTab:setParent(self.bgLayer, 2)

    self.personNode = CCNode:create()
    self.personNode:setPosition(0,0)
    self.bgLayer:addChild(self.personNode)

    self.allianceNode = CCNode:create()
    self.allianceNode:setPosition(0,0)
    self.bgLayer:addChild(self.allianceNode)

    self:initRank()
    multiTab:tabClick(1)

    G_addInfoBtn(self.bgLayer,self.layerNum,ccp(G_SW-30,85),4,"seaDrillWar_tab3_info",{anchorCcp=ccp(0.5,0.5),paramTb={{},{},{seaDrillWarVoApi:getCfg("pRankLimit")},{seaDrillWarVoApi:getCfg("aRankLimit")}}})

    local function refreshEventListener1(event,data)
        if self:checkCanRefresh() == false then
            do return end
        end
        self:initRank()
    end
    self.eventListener1 = refreshEventListener1
    eventDispatcher:addEventListener("seaDrillWar.rank",refreshEventListener1)
end

function seaDrillWarTab3:initRank()
    self.personNode:removeAllChildrenWithCleanup(true)
    self.allianceNode:removeAllChildrenWithCleanup(true)
    self.personRank = seaDrillWarVoApi:getData("personRank")
    self.allianceRank = seaDrillWarVoApi:getData("allianceRank")

    G_addScale9Sp(self.personNode,ccp(320,G_SH-230),"grayAlphaCommonBG.png",CCRect(0,0,0,0),CCSizeMake(626,25),{anchorCcp=ccp(0.5,0.5)})
    -- G_addLb(self.personNode,ccp(260,G_SH-230),getlocal("alliance_scene_button_info_name"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    G_addLb(self.personNode,ccp(50,G_SH-230),getlocal("rank"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    G_addLb(self.personNode,ccp(260,G_SH-230),getlocal("alliance_scene_button_info_name"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    G_addLb(self.personNode,ccp(400,G_SH-230),getlocal("serverwar_point"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    G_addLb(self.personNode,ccp(540,G_SH-230),getlocal("ac_yjxd_rank_troops"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})

    local callfun = function(cell,idx,cellH)
        self:tvHandler1(cell,idx,cellH)
    end

    local callfun2 = function(isMoved)
        self.isMoved = isMoved
    end
    self.tv1 = G_addTv(self.personNode,ccp(5,110),self.layerNum,CCSizeMake(630,G_SH-360),callfun,callfun2,110,#self.personRank,{anchorCcp=ccp(0,0),touchNum=12})

    if #self.personRank == 0 then
        G_addLb(self.personNode,ccp(320,G_SH/2),getlocal("serverWarLocal_noData"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    end

    G_addScale9Sp(self.personNode,ccp(320,55),"seaDrillWar_myRank.png",CCRect(0,0,0,0),CCSizeMake(630,107),{anchorCcp=ccp(0.5,0.5)})

    local head = playerVoApi:getPlayerPhotoSpGroup(playerVoApi:getPic(),{playerVoApi:getPicOther()[1],playerVoApi:getPicOther()[2]},"unionDrill_picBg.png",nil)
    head:setPosition(ccp(140,55))
    head:setAnchorPoint(ccp(0.5,0.5))
    head:setOpacity(255)
    head:setScale(0.6)
    self.personNode:addChild(head,3)

    local myScore = seaDrillWarVoApi:getData("curScore")
    self.myRank = seaDrillWarVoApi:getData("myRank")
    if self.myRank ~= -1 and self.myRank <= 3 then
        G_addSp(self.personNode,ccp(0,55),"seaDrillWar_rank"..self.myRank..".png",{anchorCcp=ccp(0,0.5)})
    else
        if self.myRank == -1 then
            G_addWrapLb(self.personNode,ccp(50,55),getlocal("backstage30816"),20,80,{anchorCcp=ccp(0.5,0.5)})
        else
            G_addLb(self.personNode,ccp(50,55),""..self.myRank,20,{anchorCcp=ccp(0.5,0.5)})
        end
    end

    G_addLb(self.personNode,ccp(260,55),playerVoApi:getPlayerName(),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    G_addLb(self.personNode,ccp(400,55),myScore,G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})

    local rewardFunc = function()
        seaDrillWarVoApi:showReward(self.layerNum+1,self,self.curTab)
    end
    G_addBtn(self.personNode,self.layerNum,ccp(560,55),"","seaDrillWar_reward1.png","seaDrillWar_reward1.png",rewardFunc,{anchorCcp=ccp(0.5,0.5)})
    
    G_addScale9Sp(self.allianceNode,ccp(320,G_SH-230),"grayAlphaCommonBG.png",CCRect(0,0,0,0),CCSizeMake(626,25),{anchorCcp=ccp(0.5,0.5)})
    G_addLb(self.allianceNode,ccp(50,G_SH-230),getlocal("rank"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    G_addLb(self.allianceNode,ccp(220,G_SH-230),getlocal("alliance_list_scene_alliance_name"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    G_addLb(self.allianceNode,ccp(400,G_SH-230),getlocal("serverwar_point"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    G_addLb(self.allianceNode,ccp(540,G_SH-230),getlocal("seaDrillWar_totalTimes"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})

    local callfun3 = function(cell,idx,cellH)
        self:tvHandler2(cell,idx,cellH)
    end

    local callfun4 = function(isMoved)
        self.isMoved = isMoved
    end
    self.tv2 = G_addTv(self.allianceNode,ccp(5,110),self.layerNum,CCSizeMake(630,G_SH-360),callfun3,callfun4,110,#self.allianceRank,{anchorCcp=ccp(0,0),touchNum=12})
    
    if #self.allianceRank == 0 then
        G_addLb(self.allianceNode,ccp(320,G_SH/2),getlocal("serverWarLocal_noData"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    end

    G_addScale9Sp(self.allianceNode,ccp(320,55),"seaDrillWar_myRank.png",CCRect(0,0,0,0),CCSizeMake(630,107),{anchorCcp=ccp(0.5,0.5)})
    local myAllianceScore = seaDrillWarVoApi:getData("myAllianceScore")
    self.myAllianceRank = seaDrillWarVoApi:getData("myAllianceRank")
    if self.myAllianceRank ~= -1 and self.myAllianceRank <= 3 then
        G_addSp(self.allianceNode,ccp(0,55),"seaDrillWar_rank"..self.myAllianceRank..".png",{anchorCcp=ccp(0,0.5)})
    else
        if self.myAllianceRank == -1 then
            G_addLb(self.allianceNode,ccp(50,55),getlocal("backstage30816"),20,{anchorCcp=ccp(0.5,0.5)})
        else
            G_addLb(self.allianceNode,ccp(50,55),""..self.myAllianceRank,20,{anchorCcp=ccp(0.5,0.5)})
        end
    end

    -- G_addLb(self.allianceNode,ccp(140,55),tostring(base.curZoneID),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})

    G_addLb(self.allianceNode,ccp(220,55),"【"..tostring(base.curZoneID).."】"..allianceVoApi:getSelfAlliance().name,G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    G_addLb(self.allianceNode,ccp(400,55),myAllianceScore,G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    G_addBtn(self.allianceNode,self.layerNum,ccp(560,55),"","seaDrillWar_reward1.png","seaDrillWar_reward1.png",rewardFunc,{anchorCcp=ccp(0.5,0.5)})
end

function seaDrillWarTab3:tvHandler1(cell,idx,cellH)
    local data = self.personRank[idx+1]
    G_addScale9Sp(cell,ccp(315,55),"ac_bbw_rank_bkg4.png",CCRect(0,0,0,0),CCSizeMake(630,107),{anchorCcp=ccp(0.5,0.5)})

    if idx < 3 then
        G_addSp(cell,ccp(0,55),"seaDrillWar_rank"..(idx+1)..".png",{anchorCcp=ccp(0,0.5)})
    else
        G_addLb(cell,ccp(50,55),""..(idx+1),20,{anchorCcp=ccp(0.5,0.5)})
    end

    local head = playerVoApi:getPlayerPhotoSpGroup(data[3],{data[4],data[5]},"unionDrill_picBg.png",nil)
    head:setPosition(ccp(140,cellH/2))
    head:setAnchorPoint(ccp(0.5,0.5))
    head:setOpacity(255)
    head:setScale(0.6)
    cell:addChild(head,3)

    G_addLb(cell,ccp(260,55),data[2],G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    G_addLb(cell,ccp(400,55),data[6],G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})

    local ckzr = function()
        seaDrillWarVoApi:showPlayerTeam(self.layerNum+1,self,data[2],string.sub(data[7].area[1],3),data[7].area[2],data[7].troops)
    end
    G_addBtn(cell,self.layerNum,ccp(540,55),"","seaDrillWar_fdj.png","seaDrillWar_fdj.png",ckzr,{anchorCcp=ccp(0.5,0.5)})
end

function seaDrillWarTab3:tvHandler2(cell,idx,cellH)
    local data = self.allianceRank[idx+1]
    G_addScale9Sp(cell,ccp(315,55),"ac_bbw_rank_bkg4.png",CCRect(0,0,0,0),CCSizeMake(630,107),{anchorCcp=ccp(0.5,0.5)})

    if idx < 3 then
        G_addSp(cell,ccp(0,55),"seaDrillWar_rank"..(idx+1)..".png",{anchorCcp=ccp(0,0.5)})
    else
        G_addLb(cell,ccp(50,55),""..(idx+1),20,{anchorCcp=ccp(0.5,0.5)})
    end

    G_addLb(cell,ccp(220,55),"【"..data[1].."】"..data[3],G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    G_addLb(cell,ccp(400,55),data[4],G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    G_addLb(cell,ccp(540,55),data[5],G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
end

function seaDrillWarTab3:changeTab()
    if self.curTab == 1 then
        self.personNode:setVisible(true)
        self.allianceNode:setVisible(false)
    else
        self.personNode:setVisible(false)
        self.allianceNode:setVisible(true)
    end
end


function seaDrillWarTab3:dispose()
    eventDispatcher:removeEventListener("seaDrillWar.rank",self.eventListener1)
end