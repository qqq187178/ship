
heroTrialNewDialog=commonDialog:new()

function heroTrialNewDialog:new(parentDialog)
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


    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/reportandchatimage.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("serverWar/serverWar2.plist")
    return nc
end

--设置对话框里的tableView
function heroTrialNewDialog:initTableView()
    self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-20, G_VisibleSizeHeight - 100))
    self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2, self.bgLayer:getContentSize().height/2-36))
    self:refresh()
end

function heroTrialNewDialog:refresh()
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
        if self.xxBkg then
            self.xxBkg:removeFromParentAndCleanup(true)
        end   
        if(self.helpPanel)then
            self.helpPanel:removeFromParentAndCleanup(true)
        end 
    else
        self:showTaskDetail()
        -- local theY
        -- if self.contentLayer then
        --     theY = self.contentLayer:getPositionY()
        -- end
        -- if theY then
        --     local tvY = self.bottomCenterY + 40
        --     self.tvHeight = theY - tvY - 5
        --     if self.tv then
        --         self.tv:setViewSize(CCSizeMake(self.bgLayer:getContentSize().width-30,self.tvHeight))
        --         self.tv:setPosition(ccp(15,tvY))
        --         self.tv:reloadData()
        --     else
        --         local function callBack(...)
        --             return self:eventHandler(...)
        --         end
        --         local hd= LuaEventHandler:createHandler(callBack)
        --         self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-30,self.tvHeight),nil)
        --         self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
        --         self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
        --         self.tv:setPosition(ccp(5,tvY))
        --         self.bgLayer:addChild(self.tv,1)
        --         self.tv:setMaxDisToBottomOrTop(200)
        --     end
        -- else
            if self.tv then
                self.tv:setPosition(ccp(0,99999))
            end
        -- end
        self:initHelpPanel()
    end
end

function heroTrialNewDialog:initHelpPanel()
    local helpPanel =CCSprite:createWithSpriteFrameName("hero_new_trial_help_bg.png")
    helpPanel:setAnchorPoint(ccp(0,1));
    helpPanel:setPosition(ccp(G_VisibleSizeWidth,G_VisibleSizeHeight-230))
    self.bgLayer:addChild(helpPanel)
    self.helpPanel = helpPanel

    local function helpPanelControl()
        if(helpPanel:getPositionX()<G_VisibleSizeWidth-10)then
            helpPanel:setPosition(ccp(G_VisibleSizeWidth,G_VisibleSizeHeight-230))
        else
            helpPanel:setPosition(ccp(G_VisibleSizeWidth-helpPanel:getContentSize().width,G_VisibleSizeHeight-230))
        end
    end
    local switchBtn = LuaCCSprite:createWithSpriteFrameName("hero_new_trial_help_btn.png",helpPanelControl)
    switchBtn:setAnchorPoint(ccp(1,0.5))
    switchBtn:setPosition(ccp(0,helpPanel:getContentSize().height-227))
    helpPanel:addChild(switchBtn)
    switchBtn:setTouchPriority(-(self.layerNum-1)*20-6)

    local posX = {53,177,305}
    for i=1,3 do
        local subTitle = getlocal("heroTrial_help_title"..i)
        local subTitleLb = GetTTFLabel(subTitle,20)
        subTitleLb:setPosition(ccp(posX[i],helpPanel:getContentSize().height-29))
        helpPanel:addChild(subTitleLb)
    end
        
    local switchBtnLb=GetTTFLabelWrap(getlocal("newhero_trial_help_panel_btn_lb"),20,CCSizeMake(25,60),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    switchBtnLb:setAnchorPoint(ccp(0.5,0.5))
    switchBtnLb:setPosition(ccp(-20,helpPanel:getContentSize().height-227))
    helpPanel:addChild(switchBtnLb,2)

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv1=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(350,390),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv1:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv1:setPosition(ccp(0,0))
    helpPanel:addChild(self.tv1,1)
    self.tv1:setMaxDisToBottomOrTop(200)
end

function heroTrialNewDialog:showTitle()
    if self.titleBg then
        self.titleBg:removeAllChildrenWithCleanup(true)
        self.titleBg:removeFromParentAndCleanup(true)
        self.titleBg = nil
    end
    local function touch( ... )
      
    end
    
    local fontSize = 20
    if self.showSelectedTask then
        if self.helpNameLb then
            self.helpNameLb:removeFromParentAndCleanup(true)
            self.helpNameLb = nil
        end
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
        self.titleBg =LuaCCScale9Sprite:createWithSpriteFrameName("hero_new_trial_up_bg.png",CCRect(55, 30, 1, 1),touch)
        self.titleBg:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-180,110))
        self.titleBg:setAnchorPoint(ccp(0,1))
        self.titleBg:setPosition(ccp(160,self.bgLayer:getContentSize().height-95))
        self.bgLayer:addChild(self.titleBg,1)

        local heroSp =heroVoApi:getHeroIcon(self.showSelectedTask.hid,heroTrialVoApi:getHeroColor(self.showSelectedTask.hid),true)
        heroSp:setScale(0.6)
        heroSp:setPosition(-75,(self.titleBg:getContentSize().height)/2 + 10)
        self.titleBg:addChild(heroSp)

        
        local desStr = ""
        if self.taskState == 1 then
            desStr = getlocal("heroTrial_point_desc",{self.showSelectedTask.tPointx,self.showSelectedTask.tPointy})
        elseif self.taskState == 2 then
            desStr = getlocal("heroTrial_point_desc_finish")
        elseif self.taskState == 3 then
            desStr = getlocal("heroTrial_point_desc_fail")
        end

        local desTv, desLabel = G_LabelTableView(CCSizeMake(self.titleBg:getContentSize().width-40,self.titleBg:getContentSize().height-20),desStr,fontSize,kCCTextAlignmentLeft)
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
                    if G_isToday(self.showSelectedTask.startTs) == true then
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
            
            local gotoItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onGoto,21,gotoStr,fontSize,11)
            self.gotoBtn=CCMenu:createWithItem(gotoItem)
            self.gotoBtn:setTouchPriority(-(self.layerNum-1)*20-6)
            self.gotoBtn:setPosition(self.bgLayer:getContentSize().width/2,self.bottomCenterY)
            self.bgLayer:addChild(self.gotoBtn,1)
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

        self.titleBg =LuaCCScale9Sprite:createWithSpriteFrameName("rankSelfItemBg.png",CCRect(20, 20, 10, 10),touch)
        self.titleBg:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-30,110))
        self.titleBg:setAnchorPoint(ccp(0.5,1))
        self.titleBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-95))
        self.bgLayer:addChild(self.titleBg,1)
        self.titleBg:setOpacity(0)

        -- 上方描述
        local desTv, desLabel = G_LabelTableView(CCSizeMake(self.titleBg:getContentSize().width-70,self.titleBg:getContentSize().height-20),getlocal("heroTrial_desc"),fontSize,kCCTextAlignmentLeft)
        self.titleBg:addChild(desTv)
        desTv:setPosition(ccp(10,10))
        desTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
        desTv:setMaxDisToBottomOrTop(200)

        local function showInfo()
            PlayEffect(audioCfg.mouseClick)
            local td=smallDialog:new()
            local tabStr = {" ",getlocal("heroTrial_desc5"),getlocal("heroTrial_desc4"),getlocal("heroTrial_desc3"),getlocal("heroTrial_desc2"),getlocal("heroTrial_desc1")," "}
            local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,28)
            sceneGame:addChild(dialog,self.layerNum+1)
        end

        local infoItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",showInfo,11,nil,nil)
        infoItem:setScale(0.8)
        local infoBtn = CCMenu:createWithItem(infoItem)
        infoBtn:setPosition(ccp(self.titleBg:getContentSize().width-35,self.titleBg:getContentSize().height/2))
        infoBtn:setTouchPriority(-(self.layerNum-1)*20-5)
        self.titleBg:addChild(infoBtn)
        
        if self.helpValueLb == nil then
            local fsize=fontSize
            if G_isLongLanguage() then
                fsize=fontSize-2
            end

            self.helpNameLb = GetTTFLabel(getlocal("heroTrial_currentHelpValue"),fsize)
            self.helpNameLb:setAnchorPoint(ccp(0,0.5))
            self.helpNameLb:setPosition(ccp(25,self.bottomCenterY))
            self.bgLayer:addChild(self.helpNameLb)

            

            self.helpValueLb=GetTTFLabel(heroTrialVoApi:getHelpValue(),fsize)
            self.helpValueLb:setAnchorPoint(ccp(0,0.5))
            self.helpValueLb:setPosition(ccp(50 + self.helpNameLb:getContentSize().width-20,self.bottomCenterY))
            self.bgLayer:addChild(self.helpValueLb)
            self.helpValueLb:setColor(G_ColorYellowPro) 


            self.helpValueIcon = CCSprite:createWithSpriteFrameName("heroTrial_heroIcon.png")
            self.helpValueIcon:setAnchorPoint(ccp(0,0.5))
            self.helpValueIcon:setPosition(ccp(self.helpValueLb:getPositionX() + self.helpValueLb:getContentSize().width+5,self.bottomCenterY))
            self.bgLayer:addChild(self.helpValueIcon)
        else
            self.helpValueLb:setString(tostring(heroTrialVoApi:getHelpValue()))
            self.helpValueIcon:setPosition(ccp(self.helpValueLb:getPositionX() + self.helpValueLb:getContentSize().width+5,self.bottomCenterY))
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
                            self.helpValueIcon:setPosition(ccp(self.helpValueLb:getPositionX() + self.helpValueLb:getContentSize().width,self.bottomCenterY))
                            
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
            local refreshItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onRefresh,6,refreshStr,24,7)
            refreshItem:setScale(0.9)
            self.refreshListBtn=CCMenu:createWithItem(refreshItem)
            self.refreshListBtn:setTouchPriority(-(self.layerNum-1)*20-6)
            self.refreshListBtn:setPosition(self.bgLayer:getContentSize().width-refreshItem:getContentSize().width/2-25-refreshItem:getContentSize().width-10+20,self.bottomCenterY)
            self.bgLayer:addChild(self.refreshListBtn)
        else
            local btnItem = tolua.cast(self.refreshListBtn:getChildByTag(6),"CCMenuItemSprite")
            local btnLb = tolua.cast(btnItem:getChildByTag(7),"CCLabelTTF")
            btnLb:setString(refreshStr)
        end

        local function callback4()
            self:close()
        end
        local btnItem4=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall.png",callback4,nil,getlocal("fight_close"),25)
        btnItem4:setAnchorPoint(ccp(0.5,0.5))
        btnItem4:setScale(0.9)
        local btnMenu4=CCMenu:createWithItem(btnItem4);
        btnMenu4:setTouchPriority(-(self.layerNum-1)*20-3);
        btnMenu4:setPosition(ccp(564,55))
        self.bgLayer:addChild(btnMenu4)
    end
end

function heroTrialNewDialog:eventHandler(handler,fn,idx,cel)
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
            tmpSize=CCSizeMake(340,44)
        elseif self.showTaskList and SizeOfTable(self.showTaskList) > 0 then
            tmpSize=CCSizeMake(625,152)
        else
            tmpSize=CCSizeMake(625,152)
        end
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellWidth=340
        local cellHeight=44
        local fontSize = 20
        if self.showSelectedTask and self.helpList then
            if SizeOfTable(self.helpList) > 0 then
                local listBg =CCSprite:createWithSpriteFrameName("hero_new_trial_help_list_bg.png")
                listBg:setAnchorPoint(ccp(0,0));
                cell:addChild(listBg)

                local helper = self.helpList[idx + 1]
                local isKilled = helper[4] == 1 and true or false
                local subTitle = ""
                local subTitleX
                for i=1,3 do
                    subTitleX = cellWidth/2+55+130*(i-2) - 51
                    if i == 1 then
                        subTitle = idx+1
                        -- subTitle = tostring(helper[1])
                    elseif i == 2 then
                        subTitle = tostring(helper[1])
                        -- subTitle = G_getDataTimeStr(tonumber(helper[3]))
                    else
                        subTitle = tostring(tonumber(helper[2]) * 100).."%"
                    end
                    local subTitleLb = GetTTFLabel(subTitle,fontSize)
                    subTitleLb:setPosition(ccp(subTitleX,cellHeight/2))
                    cell:addChild(subTitleLb)
                end
                if isKilled == true then
                    local killedLb = GetTTFLabel(getlocal("heroTrial_help_killed"),fontSize)
                    killedLb:setPosition(ccp(subTitleX + 100,cellHeight/2))
                    cell:addChild(killedLb)
                    killedLb:setColor(G_ColorGreenLine)
                end

            else
                local noHelpLb=GetTTFLabelWrap(getlocal("heroTrial_noHelp"),fontSize,CCSizeMake(cellWidth - 40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                noHelpLb:setAnchorPoint(ccp(0.5,0.5))
                noHelpLb:setPosition(cellWidth/2,cellHeight/2)
                cell:addChild(noHelpLb)
            end
        elseif self.showTaskList and SizeOfTable(self.showTaskList) > 0 then
            cellHeight=155
            -- fontSize = 24
            -- if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
            --     fontSize=20
            -- end
            local showTaskVo = self.showTaskList[idx + 1]
            local heroId = showTaskVo.hid
            local heroColor = showTaskVo.color

            -- local function touch( ... )
          
            -- end
            -- local descBg
            -- if heroColor == 1 then
            --     descBg =LuaCCScale9Sprite:createWithSpriteFrameName("heroTrial_bg_green.png",CCRect(20, 20, 10, 10),touch)
            -- elseif heroColor == 2 then
            --     descBg =LuaCCScale9Sprite:createWithSpriteFrameName("heroTrial_bg_blue.png",CCRect(20, 20, 10, 10),touch)
            -- elseif heroColor == 3 then
            --     descBg =LuaCCScale9Sprite:createWithSpriteFrameName("heroTrial_bg_purple.png",CCRect(20, 20, 10, 10),touch)
            -- else
            --     descBg =LuaCCScale9Sprite:createWithSpriteFrameName("heroTrial_bg_green.png",CCRect(20, 20, 10, 10),touch)
            -- end
            -- descBg:setContentSize(CCSizeMake(cellWidth,cellHeight - 5))
            -- descBg:setAnchorPoint(ccp(0.5,0))
            -- descBg:setPosition(ccp(cellWidth/2,5))
            -- cell:addChild(descBg)

            local descBg =CCSprite:createWithSpriteFrameName("hero_new_list_bg.png")
            descBg:setAnchorPoint(ccp(0,0));
            cell:addChild(descBg)

            local heroSp =heroVoApi:getHeroIcon(heroId,heroTrialVoApi:getHeroColor(heroId),true)
            heroSp:setScale(0.6)
            heroSp:setPosition(80,(descBg:getContentSize().height)/2)
            descBg:addChild(heroSp)

            local heroNameLb=GetTTFLabel(heroVoApi:getHeroName(heroId),fontSize)
            heroNameLb:setAnchorPoint(ccp(0,0.5))
            heroNameLb:setPosition(ccp(160,descBg:getContentSize().height - 45))
            descBg:addChild(heroNameLb)

            local difficultyLb=GetTTFLabel(getlocal("heroTrial_difficulty")..getlocal("heroTrial_difficulty_"..heroColor),fontSize)
            difficultyLb:setAnchorPoint(ccp(0,0.5))
            difficultyLb:setPosition(ccp(160,descBg:getContentSize().height - 78))
            descBg:addChild(difficultyLb,2)
            
            local theTaskVo = self.showTaskList[idx+1]
            if theTaskVo then
                local rewardCfg = heroTrialVoApi:getTaskRewardCfg(1,theTaskVo.color,theTaskVo.hid)
                if rewardCfg and type(rewardCfg) == "table" then
                    local awardTab=FormatItem(rewardCfg,true)
                    local rewardNumLb=GetTTFLabel(getlocal("newhero_trial_reward_num",{awardTab[1].num}),fontSize)
                    rewardNumLb:setAnchorPoint(ccp(0,0.5))
                    rewardNumLb:setPosition(ccp(160,descBg:getContentSize().height - 110))
                    descBg:addChild(rewardNumLb,2)
                    rewardNumLb:setColor(ccc3(226,57,57))
                end
            end

            if heroColor == 1 then
                difficultyLb:setColor(ccc3(103,237,113))
            elseif heroColor == 2 then
                difficultyLb:setColor(ccc3(77,192,255))
            elseif heroColor == 3 then
                difficultyLb:setColor(ccc3(177,105,243))
            else
                difficultyLb:setColor(ccc3(103,237,113))
            end

            -- local function onRewardBox(object,fn,tag)
            --     if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            --         local theTaskVo = self.showTaskList[tag]
            --         if theTaskVo then
            --             local rewardCfg = heroTrialVoApi:getTaskRewardCfg(1,theTaskVo.color,theTaskVo.hid)
            --             if rewardCfg and type(rewardCfg) == "table" then
            --                 local awardTab=FormatItem(rewardCfg,true)
            --                 smallDialog:showRewardDialogNew("TankInforPanel.png",CCRect(130, 50, 1, 1),true,self.layerNum+1,{getlocal("heroTrial_canGetReward")},25,awardTab,nil,getlocal("ok")) 
            --             end
            --         end
            --     end
            -- end
            -- local rewardBox = LuaCCSprite:createWithSpriteFrameName("rewardBoxBig_close.png",onRewardBox)--  SpecialBox
            -- rewardBox:setScale(0.5)
            -- rewardBox:setPosition(cellWidth - 230,descBg:getContentSize().height/2 + 10)
            -- descBg:addChild(rewardBox)
            -- rewardBox:setTouchPriority(-(self.layerNum-1)*20-2)
            -- rewardBox:setTag(idx+1)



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
            local selectBtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",selectHandler,idx+1,getlocal("heroTrial_accept"),24,11)
            local selectMenu=CCMenu:createWithItem(selectBtn)
            selectMenu:setPosition(ccp(520,descBg:getContentSize().height/2))
            selectMenu:setTouchPriority(-(self.layerNum-1)*20-2)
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
function heroTrialNewDialog:showTaskDetail()
    if self.showSelectedTask then
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        local xxBkg =CCSprite:create("public/hero_new_trial_bg.jpg")
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        xxBkg:setAnchorPoint(ccp(0.5,1))
        xxBkg:setScaleY((G_VisibleSizeHeight-82)/xxBkg:getContentSize().height)
        xxBkg:setPosition(ccp(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight-80))
        self.bgLayer:addChild(xxBkg)
        self.xxBkg = xxBkg

        local centerX = self.bgLayer:getContentSize().width/2
        -- local theY = 0

        local jiange = 16--信息之间高间隔高度
        local jiange2 = 20
        -- if(G_isIphone5()==false)then
        --     jiange2 = 6
        -- end
        local detailFontSize = 22----信息文字大小
        local rightX = 263

        self.contentLayer = CCLayer:create()--CCLayerColor:create(ccc4(255,0,0,100))--
        self.bgLayer:addChild(self.contentLayer)

        -- --援军部分
        -- local lineSp=CCSprite:createWithSpriteFrameName("LineCross.png")
        -- lineSp:setScale((self.bgLayer:getContentSize().width-40)/lineSp:getContentSize().width)
        -- lineSp:setPosition(ccp(centerX,theY))
        -- self.contentLayer:addChild(lineSp)

        -- theY = theY + 20

        -- local subTitle = ""
        -- local subTitleX
        -- for i=1,3 do
        --     subTitleX = centerX+170*(i-2) - 50
        --     subTitle = getlocal("heroTrial_help_title"..i)
        --     local subTitleLb = GetTTFLabel(subTitle,20)
        --     subTitleLb:setPosition(ccp(subTitleX,theY))
        --     self.contentLayer:addChild(subTitleLb)
        -- end
        
        -- 援军协助标题
        -- theY = theY + 20
        -- local helpTitleBg = CCSprite:createWithSpriteFrameName("TeamHeaderBg.png")
        -- helpTitleBg:setAnchorPoint(ccp(0.5,0))
        -- helpTitleBg:setPosition(ccp(centerX,theY))
        -- self.contentLayer:addChild(helpTitleBg)
        -- helpTitleBg:setOpacity(0)
        -- local helpLb = GetTTFLabel(getlocal("heroTrial_help"),25)
        -- helpLb:setPosition(getCenterPoint(helpTitleBg))
        -- helpTitleBg:addChild(helpLb)

        local function nilFunc()
        end
        local downBg = LuaCCScale9Sprite:createWithSpriteFrameName("hero_new_trial_down_bg.png",CCRect(5, 5, 605-5, 264-5),nilFunc)
        downBg:setContentSize(CCSizeMake(600,265))
        downBg:setAnchorPoint(ccp(0.5,1))
        downBg:setPosition(ccp(G_VisibleSizeWidth/2,400))
        self.contentLayer:addChild(downBg)

        local goldIcon=CCSprite:createWithSpriteFrameName("hero_new_info_title_bg.png")
        goldIcon:setAnchorPoint(ccp(0.5,1))
        goldIcon:setPosition(G_VisibleSizeWidth/2,400)
        self.contentLayer:addChild(goldIcon)

        --奖励部分
        -- theY = theY + helpTitleBg:getContentSize().height + jiange2 + 10
        -- theY = G_VisibleSizeHeight-955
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
                lightParticleS:setPosition(rewardBoxX,180 + jiange2 + 50)
                self.contentLayer:addChild(lightParticleS,1)

                local starParticleS = CCParticleSystemQuad:create("public/btnParticle/lotteryStarParticle.plist")
                starParticleS:setPositionType(kCCPositionTypeGrouped)
                starParticleS:setPosition(rewardBoxX,180 + jiange2 + 60)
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
            rewardBox:setPosition(rewardBoxX,180 + jiange2 + 60)
            self.contentLayer:addChild(rewardBox,2)
            rewardBox:setTag(i)

            local boxBg=CCSprite:createWithSpriteFrameName("hero_new_trial_reward_bg.png")
            boxBg:setAnchorPoint(ccp(0.5,0.5))
            boxBg:setPosition(rewardBoxX,180 + jiange2 + 60)
            self.contentLayer:addChild(boxBg)
            
            local priceLb
            if heroTrialVoApi:checkIfFree(i) == true then
                priceLb = GetTTFLabel(getlocal("daily_lotto_tip_2"),20)
                priceLb:setAnchorPoint(ccp(0.5,0.5))
                priceLb:setPosition(ccp(rewardBoxX,180))
                self.contentLayer:addChild(priceLb)
            else
                local goldIcon=CCSprite:createWithSpriteFrameName("IconGold.png")
                goldIcon:setAnchorPoint(ccp(1,0.5))
                goldIcon:setPosition(rewardBoxX,180)
                self.contentLayer:addChild(goldIcon)


                local cfg,cost = heroTrialVoApi:getTaskRewardCfg(i)
                priceLb = GetTTFLabel(tostring(cost),20)
                priceLb:setAnchorPoint(ccp(0,0.5))
                priceLb:setPosition(ccp(rewardBoxX,180))
                self.contentLayer:addChild(priceLb)
            end     
        end


        -- theY = theY + (jiange2 + 60) * 2
        local tipStr = ""
        if self.taskState == 1 then
            tipStr = getlocal("heroTrial_reward_normal")
        elseif self.taskState == 2 then
            tipStr = getlocal("heroTrial_reward_finish")
        elseif self.taskState == 3 then
            tipStr = getlocal("heroTrial_reward_fail")
        end
        local rewardTipLb = GetTTFLabel(tipStr,20)
        rewardTipLb:setAnchorPoint(ccp(0.5,0.5))
        rewardTipLb:setPosition(ccp(G_VisibleSizeWidth/2,375))
        self.contentLayer:addChild(rewardTipLb)
        rewardTipLb:setColor(ccc3(101,227,254))

        -- theY = theY + rewardTipLb:getContentSize().height + jiange2
        -- local rewardTitleBg = CCSprite:createWithSpriteFrameName("TeamHeaderBg.png")
        -- rewardTitleBg:setAnchorPoint(ccp(0.5,0))
        -- rewardTitleBg:setPosition(ccp(centerX,theY))
        -- self.contentLayer:addChild(rewardTitleBg)
        -- rewardTitleBg:setOpacity(0)
        -- local rewardLb = GetTTFLabel(getlocal("heroTrial_reward"),25)
        -- rewardLb:setAnchorPoint(ccp(0.5,0.5))
        -- rewardLb:setPosition(getCenterPoint(rewardTitleBg))
        -- rewardTitleBg:addChild(rewardLb)

        local yOffset = 0
        if(G_isIphone5()==false and G_isIphoneX() == false)then
             yOffset = 100
        end

        --剩余时间
        -- theY = theY + rewardTitleBg:getContentSize().height + jiange2
        if self.showSelectedTask.endTs > base.serverTime  and self.taskState == 1 then
            self.leftTimeLb = GetTTFLabel(getlocal("costTime1",{G_getTimeStr(self.showSelectedTask.endTs - base.serverTime)}),detailFontSize)
        else
            self.leftTimeLb = GetTTFLabel(getlocal("costTime1",{G_getTimeStr(0)}),detailFontSize)
        end
        self.leftTimeLb:setAnchorPoint(ccp(0.5,0.5))
        self.leftTimeLb:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-615+yOffset))
        self.contentLayer:addChild(self.leftTimeLb)
        self.leftTimeLb:setColor(ccc3(249,78,69))

        -- 坐标
        -- theY = theY +  self.leftTimeLb:getContentSize().height + jiange
        -- local pointLb = GetTTFLabel(getlocal("city_info_coordinate")..":("..self.showSelectedTask.tPointx..","..self.showSelectedTask.tPointy..")",detailFontSize)
        -- pointLb:setAnchorPoint(ccp(0,0))
        -- pointLb:setPosition(ccp(rightX,theY))
        -- self.contentLayer:addChild(pointLb)

        -- 试炼难度标题
        -- theY = theY +  pointLb:getContentSize().height + jiange
        -- local difficultyLb = GetTTFLabel(getlocal("heroTrial_difficulty"),detailFontSize)
        -- difficultyLb:setAnchorPoint(ccp(0,0))
        -- difficultyLb:setPosition(ccp(rightX,theY))
        -- self.contentLayer:addChild(difficultyLb)

        -- 试炼标题
        -- theY = theY +  difficultyLb:getContentSize().height + jiange
        local taskName = GetTTFLabel(getlocal("heroTrial_pointName",{heroVoApi:getHeroName(self.showSelectedTask.hid)}),23)
        taskName:setAnchorPoint(ccp(0.5,0.5))
        taskName:setPosition(ccp(G_VisibleSizeWidth/2-20,G_VisibleSizeHeight-580+yOffset))
        self.contentLayer:addChild(taskName)
        taskName:setColor(G_ColorYellowPro)

        -- 难度
        local difficultyValueLb = GetTTFLabel("("..getlocal("heroTrial_difficulty_"..self.showSelectedTask.color)..")",23)
        difficultyValueLb:setAnchorPoint(ccp(0,0.5))
        difficultyValueLb:setPosition(ccp(taskName:getPositionX()+taskName:getContentSize().width/2,G_VisibleSizeHeight-580+yOffset))
        self.contentLayer:addChild(difficultyValueLb)
        difficultyValueLb:setColor(ccc3(243,209,92))
        
        -- theY = theY +  taskName:getContentSize().height + jiange2
        -- local pointTitleBg = CCSprite:createWithSpriteFrameName("TeamHeaderBg.png")
        -- pointTitleBg:setPosition(ccp(centerX,theY + pointTitleBg:getContentSize().height/2))
        -- self.contentLayer:addChild(pointTitleBg)
        -- pointTitleBg:setOpacity(0)
        -- local titleLb = GetTTFLabel(getlocal("heroTrial_point"),25)
        -- titleLb:setPosition(getCenterPoint(pointTitleBg))
        -- pointTitleBg:addChild(titleLb)


        local function showInfo()
            if(self.helpPanel:getPositionX()<G_VisibleSizeWidth-10)then
                return
            end
            PlayEffect(audioCfg.mouseClick)
            local td=smallDialog:new()
            local tabStr = {" ",getlocal("heroTrial_desc5"),getlocal("heroTrial_desc4"),getlocal("heroTrial_desc3"),getlocal("heroTrial_desc2"),getlocal("heroTrial_desc1")," "}
            local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,28)
            sceneGame:addChild(dialog,self.layerNum+1)
        end

        local infoItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",showInfo,11,nil,nil)
        local infoBtn = CCMenu:createWithItem(infoItem)
        infoBtn:setPosition(ccp(self.contentLayer:getContentSize().width-60,G_VisibleSizeHeight-280))
        infoBtn:setTouchPriority(-(self.layerNum-1)*20-5)
        self.contentLayer:addChild(infoBtn)
        
        -- theY = theY + pointTitleBg:getContentSize().height
        local function nilFunc()
            if self.taskState == 1 then--未过期且未完成时前往
                if mainUI:changeToWorld()==true then
                    worldScene:focus(self.showSelectedTask.tPointx,self.showSelectedTask.tPointy)
                end
                if self.parentDialog then
                    self.parentDialog:close()
                end
                self:close()
            end
        end
        local infoLayer = LuaCCScale9Sprite:createWithSpriteFrameName("rebel_bgBox.png",CCRect(109, 70, 1, 1),nilFunc)
        infoLayer:setContentSize(CCSizeMake(220,160))
        infoLayer:setAnchorPoint(ccp(0.5,0.5))
        infoLayer:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-480+yOffset))
        self.contentLayer:addChild(infoLayer)
        infoLayer:setTouchPriority(-(self.layerNum-1)*20-5)
        infoLayer:setOpacity(0)
            
        local positionIcon = CCSprite:createWithSpriteFrameName(heroTrialVoApi:getTrialPointIcon(self.showSelectedTask.level))
        positionIcon:setPosition(ccp(infoLayer:getContentSize().width/2,infoLayer:getContentSize().height/2))
        infoLayer:addChild(positionIcon)
        positionIcon:setScale(226/positionIcon:getContentSize().width)

        if self.taskState == 1 then
            -- 分享按钮
            local function onClickShareBtn()
                if(self.helpPanel:getPositionX()<G_VisibleSizeWidth-10)then
                    return
                end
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
            local shareItem=GetButtonItem("rebel_shareBtn.png","rebel_shareBtn_down.png","rebel_shareBtn_down.png",onClickShareBtn)
            shareItem:setScale(0.8)
            local shareBtn=CCMenu:createWithItem(shareItem)
            shareBtn:setTouchPriority(-(self.layerNum-1)*20-3)
            shareBtn:setPosition(self.contentLayer:getContentSize().width-130,G_VisibleSizeHeight-280)
            self.contentLayer:addChild(shareBtn)
        else
            -- local infoMask = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function ()end)
            -- infoMask:setContentSize(CCSizeMake(infoLayer:getContentSize().width-12,infoLayer:getContentSize().height-12))
            -- infoMask:setOpacity(180)
            -- infoMask:setPosition(getCenterPoint(infoLayer))
            -- infoLayer:addChild(infoMask)

            -- local bgSp=LuaCCScale9Sprite:createWithSpriteFrameName("serverWar_title_bg.png",CCRect(38, 19, 1, 1),function ()end)
            local bgSp=CCSprite:createWithSpriteFrameName("hero_new_trial_success_bg.png")
            -- bgSp:setContentSize(CCSizeMake(infoLayer:getContentSize().width-40,40))
            bgSp:setPosition(getCenterPoint(infoLayer))
            bgSp:setAnchorPoint(ccp(0.5,0.5))
            infoLayer:addChild(bgSp)

            -- 任务情况
            local taskFinish = GetTTFLabel(getlocal("heroTrial_task_result"..self.taskState),20)
            taskFinish:setPosition(getCenterPoint(infoLayer))
            infoLayer:addChild(taskFinish)
            if self.taskState == 3 then
               taskFinish:setColor(G_ColorRed)
            end  
        end

        local bgSp=CCSprite:createWithSpriteFrameName("hero_new_trial_level_bg.png")
        bgSp:setPosition(230,infoLayer:getPositionY() + 100)
        bgSp:setAnchorPoint(ccp(0.5,0.5))
        self.contentLayer:addChild(bgSp,10)

        local positionLvLb = GetTTFLabel(self.showSelectedTask.level,20)
        positionLvLb:setPosition(230,infoLayer:getPositionY() + 100)
        self.contentLayer:addChild(positionLvLb,10)

        self.currentLife = self.showSelectedTask.currentLife
        local totalLife = self.showSelectedTask.totalLife
        local percent=100
        if self.currentLife < totalLife then
            percent = (self.currentLife/totalLife)*100
        end
        local lbHp=G_keepNumber(self.currentLife/totalLife*100,2).."%"
        AddProgramTimer(self.contentLayer,ccp(infoLayer:getPositionX(),infoLayer:getPositionY() + 100),21,22,lbHp,"hero_new_trial_bar1.png","hero_new_trial_bar2.png",23,1.3)
        self.lifeSpriteLv = self.contentLayer:getChildByTag(21);
        self.lifeSpriteLv=tolua.cast(self.lifeSpriteLv,"CCProgressTimer")
        self.lifeSpriteLv:setPercentage(percent)
        
        self.contentLayer:setPosition(ccp(10,0))
        self.contentLayer:setContentSize(CCSizeMake(centerX * 2,1))

        local function callback4()
            self:close()
        end
        local btnItem4=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall.png",callback4,nil,getlocal("fight_close"),25)
        btnItem4:setAnchorPoint(ccp(0.5,0.5))
        btnItem4:setScale(0.9)
        local btnMenu4=CCMenu:createWithItem(btnItem4);
        btnMenu4:setTouchPriority(-(self.layerNum-1)*20-3);
        btnMenu4:setPosition(ccp(564-10,55))
        self.contentLayer:addChild(btnMenu4)
    end
end

--领取奖励
function heroTrialNewDialog:getHeroTrialReward(tag)
    local rewardCfg,getCost = heroTrialVoApi:getTaskRewardCfg(tag,self.showSelectedTask.color)
    if rewardCfg then
        self:clearRewardSmallDialog()
        self.getRewardSmallDialog=smallDialog:new()
        local function afterGetReward(tag,hadReward)
            if self and self.bgLayer then
                self:clearRewardSmallDialog()
                self:refreshAfterGetReward(tag)
                local rewardCfg2,cost2 = heroTrialVoApi:getTaskRewardCfg(tag,self.showSelectedTask.color,self.showSelectedTask.hid)
                local rewardTb=FormatItem(hadReward)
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

        self.getRewardSmallDialog:initRewardDialogNew("TankInforPanel.png",CCRect(130, 50, 1, 1),true,self.layerNum+1,{getlocal("heroTrial_canGetReward2")},25,awardTab,nil,btnLb,getReward) 
    end
end

function heroTrialNewDialog:clearRewardSmallDialog()
    if self.getRewardSmallDialog then
        self.getRewardSmallDialog:close()
        self.getRewardSmallDialog = nil
    end
end

function heroTrialNewDialog:refreshAfterGetReward(tag)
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
function heroTrialNewDialog:doUserHandler()

end





function heroTrialNewDialog:tick()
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

function heroTrialNewDialog:dispose()
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("serverWar/serverWar2.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("serverWar/serverWar2.pvr.ccz")

    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/reportandchatimage.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/reportandchatimage.pvr.ccz")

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
    
    self.helpNameLb = nil
    self.helpValueLb = nil --友善值
    self.helpValueIcon = nil
    self.refreshListBtn = nil--刷新任务列表按钮
    self.gotoBtn = nil

    self.getRewardSmallDialog = nil --领奖小面板

    self.tvHeight = nil

end




