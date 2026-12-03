
heroTrialDialog=commonDialog:new()

function heroTrialDialog:new(parentDialog)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    
    self.parentDialog = parentDialog
    self.showTaskList = nil
    self.bottomCenterY = 55--友善度和刷新按钮所在


    self.leftTimeLb = nil -- 剩余时间  方便刷新
    self.currentLife = nil--当前生命值 方便刷新
    self.lifeSpriteLv = nil
    self.taskState = nil--所选任务状态 方便刷新
    self.helpList = nil
    self.rewardSpTb = nil--可领奖的sp
    self.showSelectedTask = nil --已选择任务
    
    self.helpNameLb = nil
    self.helpValueLb = nil --友善值
    self.helpValueIcon = nil
    self.refreshListBtn = nil--刷新任务列表按钮
    self.gotoBtn = nil


    self.getRewardSmallDialog = nil --领奖小面板

    self.tvHeight = nil

    G_ap("public/reportandchatimage")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("serverWar/serverWar2.plist")
    G_ap("boatImage/newUI2/newUI_build")
    G_ap("public/hero/heroBigTexture")
    return nc
end

function heroTrialDialog:dispose()
    G_rp("public/reportandchatimage")
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("serverWar/serverWar2.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("serverWar/serverWar2.pvr.ccz")
    G_rp("boatImage/newUI2/newUI_build")
    G_rp("public/hero/heroBigTexture")

    self.layerNum=nil

    self.parentDialog = nil
    self.showTaskList = nil
    self.bottomCenterY = nil--友善度和刷新按钮所在


    self.leftTimeLb = nil -- 剩余时间  方便刷新
    self.currentLife = nil--当前生命值 方便刷新
    self.lifeSpriteLv = nil
    self.taskState = nil--所选任务状态 方便刷新
    self.helpList = nil
    self.rewardSpTb = nil--可领奖的sp
    self.showSelectedTask = nil --已选择任务
    
    self.helpValueLb = nil --友善值
    self.helpValueIcon = nil
    self.refreshListBtn = nil--刷新任务列表按钮
    self.gotoBtn = nil

    self.getRewardSmallDialog = nil --领奖小面板

    self.tvHeight = nil

end

--设置对话框里的tableView
function heroTrialDialog:initTableView()

    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    G_addSp(self.bgLayer, ccp(G_SW*0.5, G_SH-75), "hero_sl_bkg.png", {anchorCcp=ccp(0.5,1), childNum=0})

    self:initUI()
end

function heroTrialDialog:initUI()
    if self.panel and not tolua.isnull(self.panel) then
        self.panel:removeFromParentAndCleanup(true)
    end
    self.panel = CCNode:create()
    self.panel:setAnchorPoint(ccp(0, 0))
    self.panel:setContentSize(CCSizeMake(G_SW,G_SH))
    self.panel:setPosition(0, 0)
    self.bgLayer:addChild(self.panel)

    self:refresh()
end

function heroTrialDialog:refresh()
    self.showTaskList = heroTrialVoApi:getTaskList()
    self.showSelectedTask = heroTrialVoApi:getSelectedTask()
    if self.showSelectedTask then
        self.taskState = heroTrialVoApi:getSelectedTaskState()--任务状态
        self.helpList = heroTrialVoApi:getHelpList()
    end
    self:showTitle()
    if self.contentLayer then
        self.contentLayer:removeAllChildrenWithCleanup(true)
        self.contentLayer:removeFromParentAndCleanup(true)
        self.contentLayer = nil
    end
    
    if self.showTaskList and SizeOfTable(self.showTaskList) > 0 then
        self.tvHeight = self.bgLayer:getContentSize().height-200-self.bottomCenterY * 2
        if self.tv then
            self.tv:setViewSize(CCSizeMake(self.bgLayer:getContentSize().width-30,self.tvHeight))
            self.tv:setPosition(ccp(15,self.bottomCenterY*2 - 10))
            self.tv:reloadData()
        else
            local function callBack(...)
                return self:eventHandler(...)
            end
            local hd= LuaEventHandler:createHandler(callBack)
            self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-30,self.tvHeight),nil)
            self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
            self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
            self.tv:setPosition(ccp(15,self.bottomCenterY*2 - 10))
            self.bgLayer:addChild(self.tv,1)
            self.tv:setMaxDisToBottomOrTop(200)
        end
    else
        self:showTaskDetail()
        local theY
        if self.contentLayer then
            theY = self.contentLayer:getPositionY()
        end
        if theY then
            local tvY = self.bottomCenterY + 40
            self.tvHeight = theY - tvY - 5
            if self.tv then
                self.tv:setViewSize(CCSizeMake(self.bgLayer:getContentSize().width-30,self.tvHeight))
                self.tv:setPosition(ccp(15,tvY))
                self.tv:reloadData()
            else
                local function callBack(...)
                    return self:eventHandler(...)
                end
                local hd= LuaEventHandler:createHandler(callBack)
                self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-30,self.tvHeight),nil)
                self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
                self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
                self.tv:setPosition(ccp(15,tvY))
                self.bgLayer:addChild(self.tv,1)
                self.tv:setMaxDisToBottomOrTop(50)
            end
        else
            if self.tv then
                self.tv:setPosition(ccp(0,99999))
            end
        end
    end
end


function heroTrialDialog:showTitle()
    if self.titleBg then
        self.titleBg:removeFromParentAndCleanup(true)
        self.titleBg = nil
    end
    if self.heroBkg then
        self.heroBkg:removeFromParentAndCleanup(true)
        self.heroBkg=nil
    end
    local function touch( ... )
      
    end
    
    local fontSize = 24
    if self.showSelectedTask then
        if self.helpValueLb then
            self.helpValueLb:removeFromParentAndCleanup(true)
            self.helpValueLb = nil
        end

        if self.helpValueIcon then
            self.helpValueIcon:removeFromParentAndCleanup(true)
            self.helpValueIcon = nil
        end
        
        if self.refreshListBtn then
            self.refreshListBtn:removeFromParentAndCleanup(true)
            self.refreshListBtn = nil
        end

        self.titleBg=G_addScale9Sp(self.bgLayer, ccp(135, G_SH-95), "BlackAlphaBg.png", CCRect(15, 15, 1, 1), CCSizeMake(G_SW-145, 110), {anchorCcp=ccp(0, 1), childNum=1})

        local bkgSy=G_SH-85
        local heroBkg=heroVoApi:getHeroIcon2(self.showSelectedTask.hid, heroTrialVoApi:getHeroColor(self.showSelectedTask.hid), self.bgLayer, nil, nil, true)
        heroBkg:setAnchorPoint(ccp(0,1))
        heroBkg:setPosition(10, bkgSy)
        heroBkg:setScale(0.8)
        self.heroBkg=heroBkg

        
        local desStr = ""
        if self.taskState == 1 then
            desStr = getlocal("heroTrial_point_desc",{self.showSelectedTask.tPointx,self.showSelectedTask.tPointy})
        elseif self.taskState == 2 then
            desStr = getlocal("heroTrial_point_desc_finish")
        elseif self.taskState == 3 then
            desStr = getlocal("heroTrial_point_desc_fail")
        end

        local sid = heroListCfg[self.showSelectedTask.hid].fusionId
        local soulNum=heroVoApi:getSoulNumListBySid(sid)
        local soulNumLb=GetTTFLabel(getlocal("soulNum",{soulNum}),G_getLS(22,18))
        soulNumLb:setAnchorPoint(ccp(0,1))
        soulNumLb:setPosition(ccp(30,self.titleBg:getContentSize().height-5))
        self.titleBg:addChild(soulNumLb)

        local tvH = soulNumLb:getPositionY()-soulNumLb:getContentSize().height
        local desTv, desLabel = G_LabelTableView(CCSizeMake(self.titleBg:getContentSize().width-40,tvH-20),desStr,G_getLS(22,18),kCCTextAlignmentLeft)
        self.titleBg:addChild(desTv)
        desTv:setPosition(ccp(30,10))
        desTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
        desTv:setMaxDisToBottomOrTop(200)
        
        local gotoStr = ""
        if self.taskState == 1 then--未过期且未完成时前往
            gotoStr = getlocal("heroTrial_point_goto")
        else
            gotoStr = getlocal("heroTrial_point_getNewTask")
        end
        if self.gotoBtn == nil then
            local function onGoto()
                if self.taskState == 1 then--未过期且未完成时前往
                    if mainUI:changeToWorld()==true then
                        worldScene:focus(self.showSelectedTask.tPointx,self.showSelectedTask.tPointy)
                    end
                    if self.parentDialog then
                        self.parentDialog:close()
                    end
                    self:close()
                else
                    local function getNewTaskList(...)
                        local function onRequestEnd(fn,data)
                            local ret,sData=base:checkServerData(data)
                            if ret==true then
                                heroTrialVoApi:clearHelpList()
                                self:refresh()
                            end
                        end
                        socketHelper:heroTrialDataGet(0,0,onRequestEnd)
                    end
                    if heroTrialVoApi:isTrialOver(self.showSelectedTask.startTs) then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("heroTrial_canNotRefresh"),30)
                    elseif self.taskState == 2 then
                        if self.showSelectedTask.rewardGet[1] == 0 then
                            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,getlocal("dialog_title_prompt"),getlocal("heroTrial_refresh_getFreeRewardFirst"),nil,self.layerNum+1,nil,nil,getNewTaskList)
                        elseif self.showSelectedTask.rewardGet[2] == 0 or self.showSelectedTask.rewardGet[3] == 0 then
                            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,getlocal("dialog_title_prompt"),getlocal("heroTrial_refresh_getRewardFirst"),nil,self.layerNum+1,nil,nil,getNewTaskList)
                        else
                            getNewTaskList()
                        end
                    elseif self.taskState == 3 then
                        getNewTaskList()
                    end
                end
            end
            
            local gotoItem=GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",onGoto,21,gotoStr,20,11)
            self.gotoBtn=CCMenu:createWithItem(gotoItem)
            self.gotoBtn:setTouchPriority(-(self.layerNum-1)*20-6)
            self.gotoBtn:setPosition(self.bgLayer:getContentSize().width/2,self.bottomCenterY)
            self.bgLayer:addChild(self.gotoBtn)
        else
            local btnItem = tolua.cast(self.gotoBtn:getChildByTag(21),"CCMenuItemSprite")
            local btnLb = tolua.cast(btnItem:getChildByTag(11),"CCLabelTTF")
            btnLb:setString(gotoStr)
        end 
    else
        if self.gotoBtn then
            self.gotoBtn:removeFromParentAndCleanup(true)
            self.gotoBtn = nil
        end

        self.titleBg=G_addScale9Sp(self.bgLayer, ccp(10, G_SH-95), "BlackAlphaBg.png", CCRect(15, 15, 1, 1), CCSizeMake(G_SW-20, 110), {anchorCcp=ccp(0, 1), opacity=0})

        local numStr=base.minister==1 and 2 or 1
        local desTv, desLabel = G_LabelTableView(CCSizeMake(self.titleBg:getContentSize().width-60,self.titleBg:getContentSize().height-20),getlocal("heroTrial_desc", {numStr}),G_getLS(20,18),kCCTextAlignmentLeft)
        self.titleBg:addChild(desTv)
        desTv:setPosition(ccp(10,10))
        desTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
        desTv:setMaxDisToBottomOrTop(200)

        local function showInfo()
            PlayEffect(audioCfg.mouseClick)
            local td=smallDialog:new()
            local tabStr = {" ",getlocal("heroTrial_desc5"),getlocal("heroTrial_desc4"),getlocal("heroTrial_desc3"),getlocal("heroTrial_desc2"),getlocal("heroTrial_desc1")," "}
            local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,G_t5)
            sceneGame:addChild(dialog,self.layerNum+1)
        end

        local infoItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",showInfo,11,nil,nil)
        infoItem:setScale(0.8)
        local infoBtn = CCMenu:createWithItem(infoItem)
        infoBtn:setPosition(ccp(self.titleBg:getContentSize().width-25,self.titleBg:getContentSize().height/2))
        infoBtn:setTouchPriority(-(self.layerNum-1)*20-5)
        self.titleBg:addChild(infoBtn)
        
        if self.helpValueLb == nil then
            self.helpValueLb=GetTTFLabel(heroTrialVoApi:getHelpValue(),22)
            self.helpValueLb:setAnchorPoint(ccp(0,0.5))
            self.helpValueLb:setPosition(ccp(G_SW*0.5-30,80))
            self.bgLayer:addChild(self.helpValueLb)
            self.helpValueLb:setColor(G_ColorYellowPro) 


            self.helpValueIcon = CCSprite:createWithSpriteFrameName("heroTrial_heroIcon.png")
            self.helpValueIcon:setAnchorPoint(ccp(0,0.5))
            self.helpValueIcon:setPosition(ccp(self.helpValueLb:getPositionX() + self.helpValueLb:getContentSize().width+5,80))
            self.bgLayer:addChild(self.helpValueIcon)
        else
            self.helpValueLb:setString(tostring(heroTrialVoApi:getHelpValue()))
            self.helpValueIcon:setPosition(ccp(self.helpValueLb:getPositionX() + self.helpValueLb:getContentSize().width+5,80))
        end
        
        local refreshStr = ""
        if heroTrialVoApi:checkIfFreeRefresh() == true then
            refreshStr = getlocal("heroTrial_point_refresh")
        else
            refreshStr = getlocal("near_info_get_another")
        end
        if self.refreshListBtn == nil then
            local function onRefresh()
                local function requestRefreshList(refreshType,cost)
                    local function onRequestEnd(fn,data)
                        local ret,sData=base:checkServerData(data)
                        if ret==true then
                            self.showTaskList = heroTrialVoApi:getTaskList()
                            if refreshType == 1 and cost > 0 then
                                playerVoApi:setGems(playerVoApi:getGems() - cost)
                            end
                            if self.tv then
                              self.tv:reloadData()
                            end
                            self.helpValueLb:setString(tostring(heroTrialVoApi:getHelpValue()))
                            self.helpValueIcon:setPositionX(self.helpValueLb:getPositionX() + self.helpValueLb:getContentSize().width)
                            
                            local btnItem = tolua.cast(self.refreshListBtn:getChildByTag(6),"CCMenuItemSprite")
                            local btnLb = tolua.cast(btnItem:getChildByTag(7),"CCLabelTTF")
                            if heroTrialVoApi:checkIfFreeRefresh() == true then
                                btnLb:setString(getlocal("heroTrial_point_refresh"))
                            else
                                btnLb:setString(getlocal("near_info_get_another"))
                            end
                        end
                    end
                    socketHelper:heroTrialDataGet(0,refreshType,onRequestEnd)
                end

                local refreshCost = heroTrialVoApi:getHelpRefreshCost()
                if refreshCost > 0 then
                    if heroTrialVoApi:getHelpValue() < refreshCost then
                        local refreshCost2 = heroTrialVoApi:getGemRefreshCost()
                        local function onConfirm2()
                            if playerVoApi:getGems() < refreshCost2 then
                                GemsNotEnoughDialog(nil,nil,refreshCost2 - playerVoApi:getGems(),self.layerNum+1,refreshCost2)
                            else
                                requestRefreshList(1,refreshCost2)
                            end
                        end
                        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm2,getlocal("dialog_title_prompt"),getlocal("heroTrial_refreshTask2",{refreshCost,refreshCost2}),nil,self.layerNum+1)
                    else
                        local function onConfirm()
                            requestRefreshList(2)
                        end
                        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("heroTrial_refreshTask1",{refreshCost}),nil,self.layerNum+1)
                    end
                else
                    requestRefreshList(0)
                end
                if(otherGuideMgr.isGuiding and otherGuideMgr.curStep and otherGuideMgr.curStep>=10 and otherGuideMgr.curStep<=12)then
                    otherGuideMgr:endNewGuid()
                end
            end
            local refreshItem=GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",onRefresh,6,refreshStr,20,7)
            self.refreshListBtn=CCMenu:createWithItem(refreshItem)
            self.refreshListBtn:setTouchPriority(-(self.layerNum-1)*20-6)
            self.refreshListBtn:setPosition(G_SW*0.5,40)
            self.bgLayer:addChild(self.refreshListBtn)
        else
            local btnItem = tolua.cast(self.refreshListBtn:getChildByTag(6),"CCMenuItemSprite")
            local btnLb = tolua.cast(btnItem:getChildByTag(7),"CCLabelTTF")
            btnLb:setString(refreshStr)
        end
    end
end


function heroTrialDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        if self.showSelectedTask then
            if self.helpList and SizeOfTable(self.helpList) > 0 then
                return SizeOfTable(self.helpList)
            end
            return 1
        else
            self.showTaskList = heroTrialVoApi:getTaskList()
            if self.showTaskList then
                return SizeOfTable(self.showTaskList)
            end
        end
        return 0
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        if self.showSelectedTask and self.helpList and SizeOfTable(self.helpList) > 0 then
            if G_isIphone5() == true then
                tmpSize=CCSizeMake(self.bgLayer:getContentSize().width-30,40)
            elseif G_isIphoneX() == true  then
                tmpSize=CCSizeMake(self.bgLayer:getContentSize().width-30,50)
            else
                tmpSize=CCSizeMake(self.bgLayer:getContentSize().width-30,30)
            end
        elseif self.showTaskList and SizeOfTable(self.showTaskList) > 0 then
            tmpSize=CCSizeMake(self.bgLayer:getContentSize().width-30,185)
        else
            tmpSize=CCSizeMake(self.bgLayer:getContentSize().width-30,self.tvHeight)
        end
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellWidth=self.bgLayer:getContentSize().width-30
        local cellHeight=180
        if self.showSelectedTask and self.helpList then
            if SizeOfTable(self.helpList) > 0 then
                if G_isIphone5() == true then
                    cellHeight=40
                elseif G_isIphoneX() == true then
                    cellHeight = 50
                else
                    cellHeight=30
                end
                fontSize = G_t5
                local helper = self.helpList[idx + 1]
                local isKilled = helper[4] == 1 and true or false
                local subTitle = ""
                local subTitleX
                for i=1,3 do
                    subTitleX = cellWidth/2+170*(i-2) - 51
                    if i == 1 then
                        subTitle = tostring(helper[1])
                    elseif i == 2 then
                        subTitle = G_getDataTimeStr(tonumber(helper[3]))
                    else
                        subTitle = tostring(tonumber(helper[2]) * 100).."%"
                    end
                    local subTitleLb = GetTTFLabel(subTitle,G_t5)
                    subTitleLb:setPosition(ccp(subTitleX,cellHeight/2))
                    cell:addChild(subTitleLb)
                end
                if isKilled == true then
                    local killedLb = GetTTFLabel(getlocal("heroTrial_help_killed"),G_t5)
                    killedLb:setPosition(ccp(subTitleX + 100,cellHeight/2))
                    cell:addChild(killedLb)
                    killedLb:setColor(G_ColorGreenLine)
                end

            else
                cellHeight=self.tvHeight
                fontSize = 30
                local noHelpLb=GetTTFLabelWrap(getlocal("heroTrial_noHelp"),G_t15,CCSizeMake(cellWidth - 40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                noHelpLb:setAnchorPoint(ccp(0.5,0.5))
                noHelpLb:setPosition(cellWidth/2,cellHeight/2)
                cell:addChild(noHelpLb)
            end
        elseif self.showTaskList and SizeOfTable(self.showTaskList) > 0 then
            cellHeight=166
            local showTaskVo = self.showTaskList[idx + 1]
            local heroId = showTaskVo.hid
            local heroColor = showTaskVo.color

            local descBg=LuaCCScale9Sprite:createWithSpriteFrameName("heroTrial_bg_green.png",CCRect(20, 20, 10, 10),function()end)

            G_addScale9Sp(descBg, ccp(125, 30), "newUI_bkg6.png", CCRect(15, 15, 1, 1), CCSizeMake(G_SW-135, 110), {anchorCcp=ccp(0, 0), childNum=0})

            local heroBkg=heroVoApi:getHeroIcon2(heroId, heroTrialVoApi:getHeroColor(heroId), descBg, nil, nil, true)
            heroBkg:setAnchorPoint(ccp(0,0))
            heroBkg:setPosition(0, 0)
            heroBkg:setScale(0.8)

            local color=G_attributeColor
            if heroColor == 1 then
                color = G_PropertyColor18
            elseif heroColor == 2 then
                color = G_PropertyColor19
            elseif heroColor == 3 then
                color = G_PropertyColor20
            else
                color = G_PropertyColor18
            end
            descBg:setContentSize(CCSizeMake(cellWidth,cellHeight - 5))
            descBg:setAnchorPoint(ccp(0.5,0))
            descBg:setPosition(ccp(cellWidth/2,5))
            descBg:setOpacity(0)
            cell:addChild(descBg)

            local sid = heroListCfg[heroId].fusionId
            local soulNum=heroVoApi:getSoulNumListBySid(sid)
            local soulNumLb=GetTTFLabel(getlocal("soulNum",{soulNum}),G_getLS(22,18))
            soulNumLb:setAnchorPoint(ccp(0,0))
            soulNumLb:setPosition(160,50)
            descBg:addChild(soulNumLb)

            local difficultyLb=GetTTFLabel(getlocal("heroTrial_difficulty")..getlocal("heroTrial_difficulty_"..heroColor),G_getLS(22,18))
            difficultyLb:setAnchorPoint(ccp(0,1))
            difficultyLb:setPosition(160,cellHeight-50)
            descBg:addChild(difficultyLb,2)
            difficultyLb:setColor(color)

            local function onRewardBox(object,fn,tag)
                if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                    local theTaskVo = self.showTaskList[tag]
                    if theTaskVo then
                        local rewardCfg,cost,otherCfg = heroTrialVoApi:getTaskRewardCfg(1,theTaskVo.color,theTaskVo.hid)
                        if rewardCfg and type(rewardCfg) == "table" then
                            local awardTab=FormatItem(rewardCfg,true)
                            if base.minister==1 and otherCfg then
                                local titleTb={getlocal("heroMiniSter_lb76"),getlocal("heroMiniSter_lb77")}
                                local rdTb={rewardCfg, otherCfg}
                                G_showReward_new(self.layerNum+1, CCSizeMake(600, 650), nil, nil, titleTb, rdTb)
                            else
                                smallDialog:showRewardDialogNew("TankInforPanel.png",CCRect(130, 50, 1, 1),true,self.layerNum+1,{getlocal("heroTrial_canGetReward")},G_t5,awardTab,nil,getlocal("ok")) 
                            end
                        end
                    end
                end
            end
            local rewardBox = LuaCCSprite:createWithSpriteFrameName("rewardBoxBig_close.png",onRewardBox)--  SpecialBox
            rewardBox:setScale(0.5)
            rewardBox:setPosition(cellWidth - 230,descBg:getContentSize().height/2 + 10)
            descBg:addChild(rewardBox)
            rewardBox:setTouchPriority(-(self.layerNum-1)*20-2)
            rewardBox:setTag(idx+1)



            local function selectHandler(tag,object)
                if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                    if G_checkClickEnable()==false then
                        do
                            return
                        end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    local theTaskVo = self.showTaskList[tag]
                    if theTaskVo then
                        if theTaskVo.hid then
                            local function selectSure()
                                local function onRequestEnd(fn,data)
                                    local ret,sData=base:checkServerData(data)
                                    if ret==true then
                                        heroTrialVoApi:clearHelpList()
                                        self:refresh()
                                    elseif sData.ret==-10014 then
                                        smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("backstage10014"),nil,self.layerNum + 1)
                                    end
                                end
                                socketHelper:heroTrialDataGet(1,theTaskVo.tid,onRequestEnd)
                            end
                            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),selectSure,getlocal("dialog_title_prompt"),getlocal("heroTrial_acceptTip",{heroVoApi:getHeroName(theTaskVo.hid),getlocal("heroTrial_difficulty2_"..theTaskVo.color)}),nil,self.layerNum+1) 
                        end
                    end
                end
            end
            local selectBtn=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",selectHandler,idx+1,getlocal("heroTrial_accept"),20,11)
            local selectMenu=CCMenu:createWithItem(selectBtn)
            selectMenu:setPosition(ccp(cellWidth-selectBtn:getContentSize().width/2-10,descBg:getContentSize().height/2))
            selectMenu:setTouchPriority(-(self.layerNum-1)*20-3)
            descBg:addChild(selectMenu)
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

--显示选中的任务的详细信息面板
function heroTrialDialog:showTaskDetail()
    if self.showSelectedTask then
        local centerX = (self.bgLayer:getContentSize().width - 20)/2
        local theY = 0

        local jiange = 16--信息之间高间隔高度
        local jiange2 = 20
        if(G_isIphone5()==false and G_isIphoneX() == false)then
            jiange2 = 6
        end
        local detailFontSize = 22----信息文字大小
        local rightX = 263

        self.contentLayer = CCLayer:create()--CCLayerColor:create(ccc4(255,0,0,100))--
        self.bgLayer:addChild(self.contentLayer)

        --援军部分
        local lineSp=CCSprite:createWithSpriteFrameName("newUI_line4.png")
        lineSp:setScaleX((self.bgLayer:getContentSize().width-40)/lineSp:getContentSize().width)
        lineSp:setPosition(ccp(centerX,theY))
        self.contentLayer:addChild(lineSp)

        theY = theY + 20

        local subTitle = ""
        local subTitleX
        for i=1,3 do
            subTitleX = centerX+170*(i-2) - 50
            subTitle = getlocal("heroTrial_help_title"..i)
            local subTitleLb = GetTTFLabel(subTitle,G_getLS(22,18))
            subTitleLb:setPosition(ccp(subTitleX,theY))
            self.contentLayer:addChild(subTitleLb)
        end
        
        theY = theY + 20

        local helpTitleBg=G_addSp(self.contentLayer, ccp(centerX,theY-10), "new_build_bkg4.png", {anchorCcp=ccp(0.5,0), childNum=1})
        local helpLb = G_addLb(helpTitleBg, G_getC(helpTitleBg), getlocal("heroTrial_help"), 22, {anchorCcp=ccp(0.5,0.5), childNum=2})


        --奖励部分
        theY = theY + helpTitleBg:getContentSize().height + jiange2 + 10

        local rewardBoxX = 0
        self.rewardSpTb={}
        local rewardNum = heroTrialVoApi:getSelectedTaskRewardNum()
        for i=1,rewardNum do
            rewardBoxX = centerX+180*(i-1)-(rewardNum - 1) * 180/2
            self.rewardSpTb[i] = {nil,nil,nil}
            local rewardBox,boxPic
            if heroTrialVoApi:checkIfHadReward(i) == false then
                local lightParticleS = CCParticleSystemQuad:create("public/btnParticle/lotteryLightParticle.plist")
                lightParticleS:setPositionType(kCCPositionTypeGrouped)
                lightParticleS:setPosition(rewardBoxX,theY + jiange2 + 50)
                self.contentLayer:addChild(lightParticleS,1)


                local starParticleS = CCParticleSystemQuad:create("public/btnParticle/lotteryStarParticle.plist")
                starParticleS:setPositionType(kCCPositionTypeGrouped)
                starParticleS:setPosition(rewardBoxX,theY + jiange2 + 60)
                self.contentLayer:addChild(starParticleS,3)

                self.rewardSpTb[i][2] = lightParticleS

                self.rewardSpTb[i][3] = starParticleS
                if self.taskState ~= 2 or heroTrialVoApi:checkIfHadReward(i) == true then
                    lightParticleS:setVisible(false)
                    starParticleS:setVisible(false)
                end

                local function onRewardBox(object,fn,tag)
                    self:getHeroTrialReward(tag)
                end
                
                -- if i == 1 then
                --     boxPic = "rewardBoxSmall_close.png"
                -- elseif i == 2 then
                --     boxPic = "rewardBoxMedium_close.png"
                -- else
                    boxPic = "rewardBoxBig_close.png"
                -- end
                rewardBox = LuaCCSprite:createWithSpriteFrameName(boxPic,onRewardBox)
                rewardBox:setTouchPriority(-(self.layerNum-1)*20-2)
            else
                -- if i == 1 then
                --     boxPic = "rewardBoxSmall_open.png"
                -- elseif i == 2 then
                --     boxPic = "rewardBoxMedium_open.png"
                -- else
                    boxPic = "rewardBoxBig_open.png"
                -- end
                rewardBox = CCSprite:createWithSpriteFrameName(boxPic)
            end

            self.rewardSpTb[i][1] = rewardBox
            rewardBox:setScale(0.6)
            rewardBox:setPosition(rewardBoxX,theY + jiange2 + 75)
            self.contentLayer:addChild(rewardBox,2)
            rewardBox:setTag(i)

            
            local priceLb
            if heroTrialVoApi:checkIfFree(i) == true then
                priceLb = GetTTFLabel(getlocal("daily_lotto_tip_2"),G_t11)
                priceLb:setAnchorPoint(ccp(0.5,0.5))
                priceLb:setPosition(ccp(rewardBoxX,theY))
                self.contentLayer:addChild(priceLb)
            else
                local goldIcon=CCSprite:createWithSpriteFrameName("IconGold.png")
                goldIcon:setAnchorPoint(ccp(1,0.5))
                goldIcon:setPosition(rewardBoxX,theY)
                self.contentLayer:addChild(goldIcon)


                local cfg,cost = heroTrialVoApi:getTaskRewardCfg(i)
                priceLb = GetTTFLabel(tostring(cost),G_t11)
                priceLb:setAnchorPoint(ccp(0,0.5))
                priceLb:setPosition(ccp(rewardBoxX,theY))
                self.contentLayer:addChild(priceLb)

            end     
        end


        theY = theY + (jiange2 + 60) * 2

        local tipStr = ""
        if self.taskState == 1 then
            tipStr = getlocal("heroTrial_reward_normal")
        elseif self.taskState == 2 then
            tipStr = getlocal("heroTrial_reward_finish")
        elseif self.taskState == 3 then
            tipStr = getlocal("heroTrial_reward_fail")
        end
        local rewardTipLb = GetTTFLabel(tipStr,G_getLS(22, 18))
        rewardTipLb:setAnchorPoint(ccp(0.5,0))
        rewardTipLb:setPosition(ccp(G_VisibleSizeWidth/2,theY-10))
        rewardTipLb:setColor(G_ColorBlue)
        self.contentLayer:addChild(rewardTipLb)

        theY = theY + rewardTipLb:getContentSize().height + jiange2-10

        local rewardTitleBg=G_addSp(self.contentLayer, ccp(centerX,theY), "new_build_bkg4.png", {anchorCcp=ccp(0.5,0), childNum=1})
        local rewardLb = G_addLb(rewardTitleBg, G_getC(rewardTitleBg), getlocal("heroTrial_reward"), 22, {anchorCcp=ccp(0.5,0.5), childNum=2})

        --目标地点信息
        theY = theY + rewardTitleBg:getContentSize().height + jiange2
        if self.showSelectedTask.endTs > base.serverTime  and self.taskState == 1 then
            self.leftTimeLb = GetTTFLabel(getlocal("costTime1",{G_getTimeStr(self.showSelectedTask.endTs - base.serverTime)}),G_t11)
        else
            self.leftTimeLb = GetTTFLabel(getlocal("costTime1",{G_getTimeStr(0)}),G_t11)
        end
        self.leftTimeLb:setAnchorPoint(ccp(0,0))
        self.leftTimeLb:setPosition(ccp(rightX,theY))
        self.contentLayer:addChild(self.leftTimeLb)

        theY = theY +  self.leftTimeLb:getContentSize().height + jiange
        local pointLb = GetTTFLabel(getlocal("city_info_coordinate")..":("..self.showSelectedTask.tPointx..","..self.showSelectedTask.tPointy..")",G_t11)
        pointLb:setAnchorPoint(ccp(0,0))
        pointLb:setPosition(ccp(rightX,theY))
        self.contentLayer:addChild(pointLb)

        theY = theY +  pointLb:getContentSize().height + jiange
        local difficultyLb = GetTTFLabel(getlocal("heroTrial_difficulty"),G_t11)
        difficultyLb:setAnchorPoint(ccp(0,0))
        difficultyLb:setPosition(ccp(rightX,theY))
        self.contentLayer:addChild(difficultyLb)

        local difficultyValueLb = GetTTFLabel(getlocal("heroTrial_difficulty_"..self.showSelectedTask.color),G_t15)
        difficultyValueLb:setAnchorPoint(ccp(0,0))
        difficultyValueLb:setPosition(ccp(rightX + difficultyLb:getContentSize().width,theY))
        self.contentLayer:addChild(difficultyValueLb)
        -- difficultyValueLb:setColor(G_ColorYellowPro)

        

        theY = theY +  difficultyLb:getContentSize().height + jiange
        local taskName = GetTTFLabel(getlocal("heroTrial_pointName",{heroVoApi:getHeroName(self.showSelectedTask.hid)}),G_t5)
        taskName:setAnchorPoint(ccp(0,0))
        taskName:setPosition(ccp(rightX,theY))
        self.contentLayer:addChild(taskName)
        -- taskName:setColor(G_ColorYellowPro)
        
        theY = theY +  taskName:getContentSize().height + jiange2-20

        local pointTitleBg=G_addSp(self.contentLayer, ccp(centerX,theY + 45*0.5), "new_build_bkg4.png", {anchorCcp=ccp(0.5,0), childNum=1})
        local titleLb = G_addLb(pointTitleBg, G_getC(pointTitleBg), getlocal("heroTrial_point"), 22, {anchorCcp=ccp(0.5,0.5), childNum=2})


        local function showInfo()
            PlayEffect(audioCfg.mouseClick)
            local td=smallDialog:new()
            local tabStr = {" ",getlocal("heroTrial_desc5"),getlocal("heroTrial_desc4"),getlocal("heroTrial_desc3"),getlocal("heroTrial_desc2"),getlocal("heroTrial_desc1")," "}
            local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,G_t5)
            sceneGame:addChild(dialog,self.layerNum+1)
        end

        local infoItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",showInfo,11,nil,nil)
        local infoBtn = CCMenu:createWithItem(infoItem)
        infoBtn:setPosition(ccp(self.contentLayer:getContentSize().width-60,pointTitleBg:getPositionY()+20))
        infoBtn:setTouchPriority(-(self.layerNum-1)*20-5)
        self.contentLayer:addChild(infoBtn,5)
        
        theY = theY + pointTitleBg:getContentSize().height

        local function nilFunc()
        end
        local infoLayer = LuaCCScale9Sprite:createWithSpriteFrameName("rebel_bgBox.png",CCRect(109, 70, 1, 1),nilFunc)
        infoLayer:setContentSize(CCSizeMake(220,160))
        infoLayer:setAnchorPoint(ccp(0,0.5))
        infoLayer:setPosition(ccp(40,pointLb:getPositionY() + pointLb:getContentSize().height + jiange/2))
        self.contentLayer:addChild(infoLayer)
        
        local positionIcon = CCSprite:createWithSpriteFrameName(heroTrialVoApi:getTrialPointIcon(self.showSelectedTask.level))
        positionIcon:setPosition(ccp(infoLayer:getContentSize().width/2,infoLayer:getContentSize().height/2))
        infoLayer:addChild(positionIcon)

        if self.taskState == 1 then
            local function onClickShareBtn()
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                --分享
                local hasAlliance=allianceVoApi:isHasAlliance()
                if hasAlliance==false then
                    local sender=playerVoApi:getUid()
                    local senderName=playerVoApi:getPlayerName()
                    -- local level=playerVoApi:getPlayerLevel()
                    -- local rank=playerVoApi:getRank()
                    base.lastSendTime=base.serverTime
                    local message=getlocal("heroTrial_shareMessage",{heroVoApi:getHeroName(self.showSelectedTask.hid)})
                    -- local params={subType=1,contentType=2,message=message,level=level,rank=rank,power=playerVoApi:getPlayerPower(),uid=playerVoApi:getUid(),name=playerVoApi:getPlayerName(),pic=playerVoApi:getPic(),pic2=playerVoApi:getPicOther(),ts=base.serverTime,vip=playerVoApi:getVipLevel(),heroTrialData={ownId=playerVoApi:getUid(),et=self.showSelectedTask.endTs}}--heroTrialData用来表示是否是名将试炼信息
                    local params=playerVoApi:getPlayerDataForChatMsg(1,2,message)
                    params["heroTrialData"]= {ownId=playerVoApi:getUid(),et=self.showSelectedTask.endTs}
                    chatVoApi:sendChatMessage(1,sender,senderName,0,"",params)
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("heroTrial_share_sucess"),28)
                else
                    local function sendReportHandle(tag,object)
                        base.lastSendTime=base.serverTime
                        local channelType=tag or 1
                        local sender=playerVoApi:getUid()
                        local senderName=playerVoApi:getPlayerName()
                        -- local level=playerVoApi:getPlayerLevel()
                        -- local rank=playerVoApi:getRank()
                        -- local allianceName
                        -- local allianceRole
                        -- if allianceVoApi:isHasAlliance() then
                        --     local allianceVo=allianceVoApi:getSelfAlliance()
                        --     allianceName=allianceVo.name
                        --     allianceRole=allianceVo.role
                        -- end
                        
                        local message=getlocal("heroTrial_shareMessage",{heroVoApi:getHeroName(self.showSelectedTask.hid)})
                        -- local params={subType=channelType,contentType=2,message=message,level=level,rank=rank,power=playerVoApi:getPlayerPower(),uid=playerVoApi:getUid(),name=playerVoApi:getPlayerName(),pic=playerVoApi:getPic(),pic2=playerVoApi:getPicOther(),ts=base.serverTime,allianceName=allianceName,allianceRole=allianceRole,vip=playerVoApi:getVipLevel(),heroTrialData={ownId=playerVoApi:getUid(),et=self.showSelectedTask.endTs}}
                        local params=playerVoApi:getPlayerDataForChatMsg(channelType,2,message)
                        params["heroTrialData"]= {ownId=playerVoApi:getUid(),et=self.showSelectedTask.endTs}
                        local aid=playerVoApi:getPlayerAid()
                        if channelType==1 then
                            chatVoApi:sendChatMessage(1,sender,senderName,0,"",params)
                        elseif aid then
                            chatVoApi:sendChatMessage(aid+1,sender,senderName,0,"",params)
                        end
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("heroTrial_share_sucess"),28)
                    end
                    require "luascript/script/game/scene/gamedialog/allianceDialog/allianceSmallDialog"
                    allianceSmallDialog:selectChannelDialog("PanelHeaderPopup.png",CCSizeMake(450,350),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,self.layerNum+1,sendReportHandle)
                end
            end
            local shareItem=GetButtonItem("hero_sl_shareBtn.png","hero_sl_shareBtn.png","hero_sl_shareBtn.png",onClickShareBtn)
            shareItem:setScale(0.8)
            local shareBtn=CCMenu:createWithItem(shareItem)
            shareBtn:setTouchPriority(-(self.layerNum-1)*20-3)
            shareBtn:setPosition(self.contentLayer:getContentSize().width - 60,infoLayer:getPositionY())
            self.contentLayer:addChild(shareBtn)
        else
            local infoMask = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function ()end)
            infoMask:setContentSize(CCSizeMake(infoLayer:getContentSize().width-12,infoLayer:getContentSize().height-12))
            infoMask:setOpacity(180)
            infoMask:setPosition(getCenterPoint(infoLayer))
            infoLayer:addChild(infoMask)

            local bgSp=LuaCCScale9Sprite:createWithSpriteFrameName("serverWar_title_bg.png",CCRect(38, 19, 1, 1),function ()end)
            bgSp:setContentSize(CCSizeMake(infoLayer:getContentSize().width-40,40))
            bgSp:setPosition(getCenterPoint(infoLayer))
            infoLayer:addChild(bgSp)

            local titlSiz = 30
            if G_getCurChoseLanguage() ~="cn" and G_getCurChoseLanguage() ~="tw" and G_getCurChoseLanguage() ~="ko" and G_getCurChoseLanguage() ~="ja" then
              titlSiz =25
            end
            local taskFinish = GetTTFLabel(getlocal("heroTrial_task_result"..self.taskState),G_t13)
            taskFinish:setPosition(getCenterPoint(infoLayer))
            infoLayer:addChild(taskFinish)
            if self.taskState == 3 then
               taskFinish:setColor(G_notOwnedColor)
            end  
        end

        self.currentLife = self.showSelectedTask.currentLife
        local totalLife = self.showSelectedTask.totalLife
        local percent=100
        if self.currentLife < totalLife then
            percent = (self.currentLife/totalLife)*100
        end
        local lbHp=G_keepNumber(self.currentLife/totalLife*100,2).."%"
        AddProgramTimer(self.contentLayer,ccp(infoLayer:getPositionX() + infoLayer:getContentSize().width/2,infoLayer:getPositionY() - 40),21,22,lbHp,"heroTrial_bar_bg.png","heroTrial_bar.png",23,1.3)
        self.lifeSpriteLv = self.contentLayer:getChildByTag(21);
        self.lifeSpriteLv=tolua.cast(self.lifeSpriteLv,"CCProgressTimer")
        self.lifeSpriteLv:setPercentage(percent)
        
        self.contentLayer:setPosition(ccp(10,self.titleBg:getPositionY() - self.titleBg:getContentSize().height- theY - jiange2-50))
        self.contentLayer:setContentSize(CCSizeMake(centerX * 2,theY))
    end
end

--领取奖励
function heroTrialDialog:getHeroTrialReward(tag)
    local rewardCfg,getCost,otherCfg = heroTrialVoApi:getTaskRewardCfg(tag,self.showSelectedTask.color)
    if rewardCfg then
        self:clearRewardSmallDialog()
        self.getRewardSmallDialog=smallDialog:new()
        local function afterGetReward(tag,hadReward)
            if self and self.bgLayer then
                self:clearRewardSmallDialog()
                self:refreshAfterGetReward(tag)
                if base.minister==1 then
                    local rewardTb = FormatItem2(hadReward, nil, true)
                    if rewardTb and #rewardTb > 0 then
                        for k, v in pairs(rewardTb) do
                            if v.type=="h" and v.eType == "s" then
                                heroVoApi:addSoul(v.key,v.num)
                             else
                                G_addPlayerAward(v.type,v.key,v.id,v.num,nil,true)
                             end
                        end
                    end
                    if getCost > 0 then
                        playerVoApi:setGems(playerVoApi:getGems() - getCost)
                    end
                else
                    local rewardCfg2,cost2,otherCfg2 = heroTrialVoApi:getTaskRewardCfg(tag,self.showSelectedTask.color,self.showSelectedTask.hid)
                    local rewardTb=FormatItem2(hadReward)
                    local award=rewardTb[1]
                    if award then
                        if award.type=="h" then
                           heroVoApi:addSoul(award.key,award.num)
                        else
                           G_addPlayerAward(award.type,award.key,award.id,award.num,false,true)
                        end
                        
                        if cost2 > 0 then
                            playerVoApi:setGems(playerVoApi:getGems() - cost2)
                        end
                        G_recruitShowReward(award,self.layerNum+1,getlocal("heroTrial_reward_tip"))
                    end
                end
                self:showTitle()
            end
        end
        local function getReward()
            if self.taskState == 2 then
                if heroTrialVoApi:checkIfCanGetRewardByIndex(tag) == true then
                    -- todo 免费奖励  直接领取
                    local function onRequestEnd(fn,data)
                        local ret,sData=base:checkServerData(data)
                        if ret==true then
                            if sData and sData.data and sData.data.reward then
                                afterGetReward(tag,sData.data.reward)
                            end
                        elseif sData.ret==-10017 then
                            self:clearRewardSmallDialog()
                            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("backstage10017"),nil,self.layerNum + 1)
                        end
                    end
                    socketHelper:heroTrialDataGet(2,tag,onRequestEnd)
                elseif heroTrialVoApi:checkIfHadReward(tag) == false then
                    -- todo 花钻石购买
                    local function touchBuy()
                        local function onRequestEnd(fn,data)
                            local ret,sData=base:checkServerData(data)
                            if ret==true then
                                if sData and sData.data and sData.data.reward then
                                    afterGetReward(tag,sData.data.reward)
                                end
                            elseif sData.ret==-10017 then
                                self:clearRewardSmallDialog()
                                smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("backstage10017"),nil,self.layerNum + 1)
                            end
                        end
                        socketHelper:heroTrialDataGet(2,tag,onRequestEnd)
                    end
                    local function cancelBuy()
                        self:clearRewardSmallDialog()
                    end
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),touchBuy,getlocal("dialog_title_prompt"),getlocal("heroTrial_costBuy_tip",{getCost}),nil,self.layerNum+1,nil,nil,cancelBuy)
                else
                    self:clearRewardSmallDialog()
                end
            else
                self:clearRewardSmallDialog()
            end
        end
        local btnLb = ""
        if self.taskState == 2 then
            btnLb = getlocal("daily_scene_get")
        else
            btnLb = getlocal("confirm")
        end 
        local awardTab=FormatItem(rewardCfg,true)
        if base.minister==1 and otherCfg then
            local titleTb={getlocal("heroMiniSter_lb76"),getlocal("heroMiniSter_lb77")}
            local rdTb={rewardCfg, otherCfg}
            G_showReward_new(self.layerNum+1, CCSizeMake(600, 650), btnLb, getReward, titleTb, rdTb, getlocal("heroTrial_title"))
        else
            self.getRewardSmallDialog:initRewardDialogNew("TankInforPanel.png",CCRect(130, 50, 1, 1),true,self.layerNum+1,{getlocal("heroTrial_canGetReward2")},G_t5,awardTab,nil,btnLb,getReward) 
        end
    end
end

function heroTrialDialog:clearRewardSmallDialog()
    if self.getRewardSmallDialog then
        self.getRewardSmallDialog:close()
        self.getRewardSmallDialog = nil
    end
end

function heroTrialDialog:refreshAfterGetReward(tag)
    self.showSelectedTask = heroTrialVoApi:getSelectedTask()
    if self.showSelectedTask then
        self.taskState = heroTrialVoApi:getSelectedTaskState()--任务状态
    end
    local rewardBox,lightParticleS,starParticleS
    if self.rewardSpTb[tag][1] then
     rewardBox = tolua.cast(self.rewardSpTb[tag][1],"CCSprite")
    end

    if self.rewardSpTb[tag][2] then
     lightParticleS = tolua.cast(self.rewardSpTb[tag][2],"CCSprite")
    end

    if self.rewardSpTb[tag][3] then
     starParticleS = tolua.cast(self.rewardSpTb[tag][3],"CCSprite")
    end

    if rewardBox then
        local boxPic
        -- if tag == 1 then
        --     boxPic = "rewardBoxSmall_open.png"
        -- elseif tag == 2 then
        --     boxPic = "rewardBoxMedium_open.png"
        -- else
            boxPic = "rewardBoxBig_open.png"
        -- end
        local openBox = CCSprite:createWithSpriteFrameName(boxPic)
        openBox:setPosition(rewardBox:getPosition())
        openBox:setScale(0.6)
        self.contentLayer:addChild(openBox)

        rewardBox:removeFromParentAndCleanup(true)
        rewardBox = nil
        self.rewardSpTb[tag][1] = openBox

    end

    if lightParticleS then
        lightParticleS:removeFromParentAndCleanup(true)
        lightParticleS = nil
        self.rewardSpTb[tag][2] = nil
    end

    if starParticleS then
        starParticleS:removeFromParentAndCleanup(true)
        starParticleS = nil
        self.rewardSpTb[tag][3] = nil
    end
end

--用户处理特殊需求,没有可以不写此方法
function heroTrialDialog:doUserHandler()

end





function heroTrialDialog:tick()
    if self.showSelectedTask then
        local state = heroTrialVoApi:getSelectedTaskState()--任务状态
        if self.taskState ~= state then
            self.taskState = state
            --任务状态发生了改变
            self:refresh()
        else
            local cLife = self.showSelectedTask.currentLife
            if self.currentLife ~= cLife then
            -- 生命值发生了改变
                self.currentLife = cLife
                local totalLife = self.showSelectedTask.totalLife
                local percent=100
                if self.currentLife < totalLife then
                    percent = (self.currentLife/totalLife) * 100
                end
                local lbHp=G_keepNumber(self.currentLife/totalLife*100,2).."%"
                if self.lifeSpriteLv then
                    self.lifeSpriteLv:setPercentage(percent)
                    local hpLb = tolua.cast(self.lifeSpriteLv:getChildByTag(22),"CCLabelTTF")
                    hpLb:setString(lbHp)
                end

                
                
            end
            if self.showSelectedTask.endTs and self.showSelectedTask.endTs >= base.serverTime and self.taskState == 1 then
                if self.leftTimeLb then
                    self.leftTimeLb:setString(getlocal("costTime1",{G_getTimeStr(self.showSelectedTask.endTs - base.serverTime)}))
                end
            end
        end
    end
    
end






