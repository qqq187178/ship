aDTaskDialog=commonDialog:new()

function aDTaskDialog:new(bid,data)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.buildId = bid
    self.taskAutoRefreshTime = nil
    self.dmgValueLb = nil
    self.hpValueLb = nil
    self.data = data
    G_ap("public/allianceDomain/allianceDomainImage2")
    G_ap("public/allianceDomain/allianceDomainMiniMap")

    -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/mainUi/activity/acKafkaGift.plist")
    --地形图片
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/worldMap/richMineAndLandForm.plist")
    return nc
end

--设置对话框里的tableView
function aDTaskDialog:initTableView()
    self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight - 105))
    self.panelLineBg:setAnchorPoint(ccp(0,0))
    self.panelLineBg:setPosition(ccp(0,20)) 
    
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local topBg = CCSprite:create("public/allianceDomain/aD_contentBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    topBg:setAnchorPoint(ccp(0.5,1))
    topBg:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight - 90))
    local topBgScale = 1.15
    topBg:setScale(topBgScale)
    self.bgLayer:addChild(topBg)

    local function showInfo()
        PlayEffect(audioCfg.mouseClick) 
        local tabStr={"\n",
        getlocal("allianceDomain_type1_info4",{allianceDomainVoApi:getTimeStr(allianceCity.mainTime[2][1],allianceCity.mainTime[2][2]),allianceDomainVoApi:getTimeStr(allianceCity.realPubTaskTime[1],allianceCity.realPubTaskTime[2]),allianceDomainVoApi:getTimeStr(allianceCity.realPubTaskTime[1],allianceCity.realPubTaskTime[2])}),"\n",
        getlocal("allianceDomain_type1_info3",{allianceDomainVoApi:getTimeStr(allianceCity.pubTaskTime[1],allianceCity.pubTaskTime[2])}),"\n",
        getlocal("allianceDomain_type1_info2"),"\n",
        getlocal("allianceDomain_type1_info1"),"\n",
        "\n"}
        local tabColor={}--{nil,G_ColorYellowPro,nil}
        local td=smallDialog:new()
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,22,tabColor,nil,nil,true)
        sceneGame:addChild(dialog,self.layerNum+1) 
    end
    local infoItem = GetButtonItem("aD_infoBtn.png","aD_infoBtnDown.png","aD_infoBtnDown.png",showInfo,11,nil,nil)
    local infoBtn = CCMenu:createWithItem(infoItem)
    infoBtn:setPosition(ccp(50,G_VisibleSizeHeight - 120))
    infoBtn:setTouchPriority(-(self.layerNum-1)*20-3)
    self.bgLayer:addChild(infoBtn)
    
    local fontSize,fontColor = G_getLS(20,18),ccc3(101,227,254)
    local posX = G_VisibleSizeWidth/2 - 40
    local posY = topBg:getPositionY() - topBg:getContentSize().height/2 + 10
    
    local buildVo = allianceDomainVoApi:getBuildiingVoByBId(self.buildId)
    local buildIcon = allianceDomainVoApi:getBuildingIconByTypeAndLv(1,buildVo.level)
    local buildSp = CCSprite:createWithSpriteFrameName(buildIcon)
    buildSp:setAnchorPoint(ccp(0.5,0.5))
    buildSp:setPosition(ccp(150,posY))
    self.bgLayer:addChild(buildSp)

    if allianceDomainVoApi:checkIsDomainWarStart()==true then
        posY = posY + 85
    else
        posY = posY + 45
    end

    --攻击
    local icon = CCSprite:createWithSpriteFrameName("aD_icon1.png")
    icon:setPosition(ccp(posX,posY))
    self.bgLayer:addChild(icon)
    local addHp,addDmg = allianceDomainVoApi:getAddHpAndDmg()
    local name,pic = allianceDomainVoApi:getAddValueInfo("dmg")
    local dmgLb = GetTTFLabel(getlocal(name)..":",fontSize)
    dmgLb:setAnchorPoint(ccp(0,0.5))
    dmgLb:setPosition(posX + icon:getContentSize().width/2,posY)
    self.bgLayer:addChild(dmgLb)
    dmgLb:setColor(fontColor)
    
    self.dmgValueLb = GetTTFLabel("+"..(string.format("%.2f",addDmg * 100)).."%",fontSize)
    self.dmgValueLb:setAnchorPoint(ccp(0,0.5))
    self.dmgValueLb:setPosition(dmgLb:getPositionX() + dmgLb:getContentSize().width,posY)
    self.bgLayer:addChild(self.dmgValueLb)
    self.dmgValueLb:setColor(ccc3(75,226,125))

    posY = posY - 40
    --血量
    icon = CCSprite:createWithSpriteFrameName("aD_icon1.png")
    icon:setPosition(ccp(posX,posY))
    self.bgLayer:addChild(icon)
    
    local name,pic = allianceDomainVoApi:getAddValueInfo("hp")
    local hpLb = GetTTFLabel(getlocal(name)..":",fontSize)
    hpLb:setAnchorPoint(ccp(0,0.5))
    hpLb:setPosition(posX + icon:getContentSize().width/2,posY)
    self.bgLayer:addChild(hpLb)
    hpLb:setColor(fontColor)

    self.hpValueLb = GetTTFLabel("+"..(string.format("%.2f",addHp * 100)).."%",fontSize)
    self.hpValueLb:setAnchorPoint(ccp(0,0.5))
    self.hpValueLb:setPosition(hpLb:getPositionX() + hpLb:getContentSize().width,posY)
    self.bgLayer:addChild(self.hpValueLb)
    self.hpValueLb:setColor(ccc3(75,226,125))

    -- 基地坐标
    if self.data then
        posY = posY - 40

        icon = CCSprite:createWithSpriteFrameName("aD_icon2.png")
        icon:setPosition(ccp(posX,posY))
        self.bgLayer:addChild(icon)

        local posNameLb = GetTTFLabel(getlocal("city_info_coordinate")..":",fontSize)
        posNameLb:setAnchorPoint(ccp(0,0.5))
        posNameLb:setPosition(posX + icon:getContentSize().width/2,posY)
        self.bgLayer:addChild(posNameLb)
        posNameLb:setColor(fontColor)

        local posLb = GetTTFLabel("("..self.data.x..","..self.data.y..")",fontSize)
        posLb:setAnchorPoint(ccp(0,0.5))
        posLb:setPosition(posNameLb:getPositionX() + posNameLb:getContentSize().width,posY)
        self.bgLayer:addChild(posLb)
        posLb:setColor(ccc3(75,226,125))
    end

    if allianceDomainVoApi:checkIsDomainWarStart()==true then
        posY = posY - 40
        -- 基地耐久
        icon = CCSprite:createWithSpriteFrameName("aD_icon2.png")
        icon:setPosition(ccp(posX,posY))
        self.bgLayer:addChild(icon)
        
        local durableLb = GetTTFLabel(getlocal("allianceDomain_hp")..":",fontSize)
        durableLb:setAnchorPoint(ccp(0,0.5))
        durableLb:setPosition(posX + icon:getContentSize().width/2,posY)
        self.bgLayer:addChild(durableLb)
        durableLb:setColor(fontColor)

        self.durableValueLb = GetTTFLabel("",fontSize)
        self.durableValueLb:setAnchorPoint(ccp(0,0.5))
        self.durableValueLb:setPosition(durableLb:getPositionX() + durableLb:getContentSize().width,posY)
        self.bgLayer:addChild(self.durableValueLb)
        self.durableValueLb:setColor(ccc3(75,226,125))
        
        if self.data then
            posY = posY - 40
            -- 地形
            icon = CCSprite:createWithSpriteFrameName("aD_icon2.png")
            icon:setPosition(ccp(posX,posY))
            self.bgLayer:addChild(icon)
            
            local landType=worldBaseVoApi:getGroundType(self.data.x,self.data.y)
            local seaTypeLb = GetTTFLabel(getlocal("BossBattle_ground"),fontSize)
            seaTypeLb:setAnchorPoint(ccp(0,0.5))
            seaTypeLb:setPosition(posX + icon:getContentSize().width/2,posY)
            self.bgLayer:addChild(seaTypeLb)
            seaTypeLb:setColor(fontColor)

            local seaTypeValueLb = GetTTFLabel(": "..getlocal("world_ground_name_"..landType),fontSize)
            seaTypeValueLb:setAnchorPoint(ccp(0,0.5))
            seaTypeValueLb:setPosition(seaTypeLb:getPositionX() + seaTypeLb:getContentSize().width,posY)
            self.bgLayer:addChild(seaTypeValueLb)
            seaTypeValueLb:setColor(ccc3(75,226,125))

            local function onShowLandType()
                G_showLandType(self.layerNum+1,self.data.x,self.data.y)
            end
            local landTypeInfoItem=GetButtonItem("rebel_desBtn.png","rebel_desBtn_down.png","rebel_desBtn_down.png",onShowLandType)
            landTypeInfoItem:setScale(0.6)
            landTypeInfoItem:setAnchorPoint(ccp(0,0.5))
            landTypeInfoItem:setPosition(seaTypeValueLb:getPositionX() + seaTypeValueLb:getContentSize().width+5,posY)
            local landTypeInfoBtn=CCMenu:createWithItem(landTypeInfoItem)
            landTypeInfoBtn:setPosition(0,0)
            landTypeInfoBtn:setTouchPriority(-(self.layerNum-1)*20-3)
            self.bgLayer:addChild(landTypeInfoBtn)
        end
    end

    posY = topBg:getPositionY() - topBg:getContentSize().height*topBgScale

    if base.domainTechSwitch==1 then

        spriteController:addPlist("public/domainTech/domainTechImage.plist")
        spriteController:addTexture("public/domainTech/domainTechImage.pvr.ccz")

        local function showDomainTechHandler()
            PlayEffect(audioCfg.mouseClick)
            domainTechVoApi:showDomainTechMainDialog(self.layerNum+1)
        end

        local function addAction(parent,flag,direct)
            local actionSp1 = CCSprite:createWithSpriteFrameName("domainTech_mainFlag"..flag..".png")
            actionSp1:setPosition(getCenterPoint(parent))
            parent:addChild(actionSp1,-1)

            local acRotate = CCRotateBy:create(0.75,90*direct)
            local acRepeat = CCRepeatForever:create(acRotate)
            actionSp1:runAction(acRepeat)
        end

        local btnSp = {}
        for k=1,3 do
            if k==3 then
                btnSp[k] = GraySprite:createWithSpriteFrameName("domainTech_mainFlag3.png")
            else
                btnSp[k] = CCSprite:createWithSpriteFrameName("domainTech_mainFlag3.png")
                addAction(btnSp[k],2,1)
                addAction(btnSp[k],1,-1)
                if k==2 then
                    btnSp[k]:setScale(0.9)
                    btnSp[k]:setPosition(btnSp[k]:getContentSize().width*0.05,btnSp[k]:getContentSize().height*0.05)
                end
            end
        end
               
        local operateItem = CCMenuItemSprite:create(btnSp[1],btnSp[2],btnSp[3])
        operateItem:registerScriptTapHandler(showDomainTechHandler)
        operateItem:setPosition(G_VisibleSizeWidth-90, G_VisibleSizeHeight-190)

        local operateMenu = CCMenu:createWithItem(operateItem)
        operateMenu:setPosition(0,0)
        operateMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
        self.bgLayer:addChild(operateMenu)

        local btnLb = GetTTFLabelWrap(getlocal("domainTech_title"),G_getLS(20,16),CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter,"Helvetica-Bold")
        btnLb:setAnchorPoint(ccp(0.5,0.5))
        btnLb:setPosition(operateItem:getContentSize().width/2,0)
        operateItem:addChild(btnLb)
    end

    --任务
    local taskLine = CCSprite:createWithSpriteFrameName("aD_line2.png")
    taskLine:setAnchorPoint(ccp(0.5,0))
    taskLine:setPosition(ccp(G_VisibleSizeWidth/2,posY))
    self.bgLayer:addChild(taskLine)

    local function callback(...)
        return self:eventHandler(...)
    end
    local hd=LuaEventHandler:createHandler(callback)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,posY - 100),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    self.tv:setPosition(0,100)
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(80)

    self.taskAutoRefreshTime = allianceDomainVoApi:getTaskNextRefreshTime()

    local function refreshDurableLb(nowDura)
        if self.durableValueLb then
            local buildVo = allianceDomainVoApi:getBuildiingVoByBId(self.buildId)
            local maxDura = allianceDomainVoApi:getBuildMaxDurable(allianceBuid.btype[self.buildId],buildVo.level)
            local showDura = maxDura-nowDura
            self.durableValueLb:setString(showDura.."/"..maxDura)
            if showDura<=0 then
                self.durableValueLb:setColor(G_ColorRed)
            end
        end
    end
    allianceDomainVoApi:requestBuildDurable(refreshDurableLb,self.buildId)
end


function aDTaskDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return 5
    elseif fn=="tableCellSizeForIndex" then
        if idx == 0 or idx == 2 then
            return CCSizeMake(G_VisibleSizeWidth,80)
        end
        return CCSizeMake(G_VisibleSizeWidth,150)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        if idx == 0 or idx == 2 then
            local bg = CCSprite:createWithSpriteFrameName("aD_line3.png")
            bg:setAnchorPoint(ccp(0.5,0.5))
            bg:setPosition(ccp(G_VisibleSizeWidth/2,40))
            cell:addChild(bg)
            local str
            if idx == 0 then
                str = getlocal("allianceDomain_task_alliance")
            else
                str = getlocal("allianceDomain_task_person")
                local tipLb = GetTTFLabel(getlocal("allianceDomain_task_pUpdate",{allianceDomainVoApi:getTimeStr(allianceCity.pubTaskTime[1],allianceCity.pubTaskTime[2])}),20)
                tipLb:setAnchorPoint(ccp(0.5,0))
                tipLb:setPosition(ccp(G_VisibleSizeWidth/2,-10))
                cell:addChild(tipLb)
                tipLb:setColor(G_ColorRed)
            end
            local titleLb = GetTTFLabel(str,20)
            titleLb:setAnchorPoint(ccp(0.5,0.5))
            titleLb:setPosition(ccp(G_VisibleSizeWidth/2,40))
            cell:addChild(titleLb)
            return cell
        end

        local lineSp =LuaCCScale9Sprite:createWithSpriteFrameName("ladder_rank_cell_line.png",CCRect(39, 1, 1, 1),function()end)
        lineSp:setContentSize(CCSizeMake(G_VisibleSizeWidth-45,lineSp:getContentSize().height))
        lineSp:setAnchorPoint(ccp(0.5,0))
        lineSp:setPosition(ccp(G_VisibleSizeWidth/2,0))
        cell:addChild(lineSp)

        local posY = 75
        local descY = posY + 5
        local scheduleY = posY - 5--进度的Y坐标
        local fontSize = 20
        if G_isLongLanguage() then
            fontSize=18
        end
        local fontBtn,btnColor = 30,ccc3(205,253,255)

        local function rewardHandler(tag,object)
            PlayEffect(audioCfg.mouseClick)
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                local task
                if tag == 2 then
                    task = allianceDomainVoApi:getAllianceTask()
                    local isReleased = task:getIsRelease()
                    if isReleased == false then
                        do return end
                    end
                elseif tag > 3 then
                    local taskTb = allianceDomainVoApi:getTaskTb()
                    task = taskTb[tag-3]
                end
                if task then
                    if task:checkIfFinished()==true and task.isReward ~= 1 then
                        local function callback()
                            self:refresh()
                        end
                        allianceDomainVoApi:getTaskReward(task.type,task.sid,task.sIndex,callback)
                    end
                end
            end
        end   
        local rewardItem=GetButtonItem("newUI_reward_btn.png","newUI_reward_btn_down.png","newUI_reward_btn_down.png",rewardHandler,idx+1)
        rewardItem:setAnchorPoint(ccp(0.5,0.5))
        rewardItem:setScale(0.6)
        local rewardBtn=CCMenu:createWithItem(rewardItem)
        rewardBtn:setPosition(ccp(G_VisibleSizeWidth - 80,posY))
        rewardBtn:setTouchPriority(-(self.layerNum-1)*20-3)
        cell:addChild(rewardBtn)
        



        local function onViewReward(tag,object)
            PlayEffect(audioCfg.mouseClick)
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                local task
                if tag == 2 then
                    task = allianceDomainVoApi:getAllianceTask()
                    local isReleased = task:getIsRelease()
                    if isReleased == false then
                        do return end
                    end
                elseif tag > 3 then
                    local taskTb = allianceDomainVoApi:getTaskTb()
                    task = taskTb[tag-3]
                end
                if task then
                    if task:checkIfFinished()==false then
                        --查看奖励
                        local aTaskReward,pTaskReward = allianceDomainVoApi:getTaskRewardTb(task.type,task.sid,task.sIndex)
                        require "luascript/script/game/scene/gamedialog/allianceDialog/allianceDomain/aDTaskRewardSDialog"
                        local taskRewardSmallDialog=aDTaskRewardSDialog:new()
                        taskRewardSmallDialog:init(self.layerNum+1,FormatItem(aTaskReward,true),FormatItem(pTaskReward,true),nil,task.type == 2)
                    end
                end
            end
        end
        local viewRewardItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onViewReward,idx+1,getlocal("award"),fontBtn,11)
        viewRewardItem:setScale(0.6)
        local btnLb = tolua.cast(viewRewardItem:getChildByTag(11),"CCLabelTTF")
        if btnLb then
            btnLb:setColor(btnColor)
        end
        local viewRewardBtn=CCMenu:createWithItem(viewRewardItem)
        viewRewardBtn:setPosition(ccp(G_VisibleSizeWidth - 80,posY))
        viewRewardBtn:setTouchPriority(-(self.layerNum-1)*20-3)
        cell:addChild(viewRewardBtn)

        

        local descStr,showTask
        if idx == 1 then
            local allianceTask = allianceDomainVoApi:getAllianceTask()
            local isReleased = allianceTask:getIsRelease()--军团任务是否已发布
            if allianceTask and isReleased == true then
                descStr,taskIcon = allianceDomainVoApi:getTaskDescAndIcon(allianceTask)
                showTask = allianceTask

                local function onView()
                    if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                        if G_checkClickEnable()==false then
                            do
                                return
                            end
                        else
                            base.setWaitTime=G_getCurDeviceMillTime()
                        end
                        self:viewTask()
                    end
                end
                local viewItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onView,nil,getlocal("alliance_list_check_info"),fontBtn,11)
                viewItem:setScale(0.6)
                local btnLb = tolua.cast(viewItem:getChildByTag(11),"CCLabelTTF")
                if btnLb then
                    btnLb:setColor(btnColor)
                end
                local viewBtn=CCMenu:createWithItem(viewItem)
                viewBtn:setTouchPriority(-(self.layerNum-1)*20-4)
                viewBtn:setPosition(G_VisibleSizeWidth - 80,posY+30)
                cell:addChild(viewBtn)
                if allianceTask:checkIfFinished()==false then
                    viewRewardBtn:setPosition(ccp(G_VisibleSizeWidth - 80,posY - 30))
                    rewardBtn:setVisible(false)
                    rewardItem:setEnabled(false)
                    viewRewardBtn:setVisible(true)
                    viewRewardItem:setEnabled(true)
                else
                    rewardBtn:setPosition(ccp(G_VisibleSizeWidth - 80,posY - 30))
                    rewardBtn:setVisible(true)
                    if allianceTask.isReward == 1 then
                        rewardItem:setEnabled(false)
                    else
                        rewardItem:setEnabled(true)
                    end
                    viewRewardBtn:setVisible(false)
                    viewRewardItem:setEnabled(false)
                end
            else
                rewardBtn:setVisible(false)
                rewardItem:setEnabled(false)
                viewRewardBtn:setVisible(false)
                viewRewardItem:setEnabled(false)
                descStr = getlocal("allianceDomain_noAllianceTask",{allianceDomainVoApi:getTimeStr(allianceCity.mainTime[2][1],allianceCity.mainTime[2][2]),allianceDomainVoApi:getTimeStr(allianceCity.realPubTaskTime[1],allianceCity.realPubTaskTime[2]),allianceDomainVoApi:getTimeStr(allianceCity.realPubTaskTime[1],allianceCity.realPubTaskTime[2])})
                if allianceDomainVoApi:checkIsLeader() == true then
                    local function onRelease()
                        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                            if G_checkClickEnable()==false then
                                do
                                    return
                                end
                            else
                                base.setWaitTime=G_getCurDeviceMillTime()
                            end
                            self:releaseTask()
                        end
                    end
                    local fabuItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onRelease,nil,getlocal("allianceDomain_task_release"),fontBtn,11)
                    fabuItem:setScale(0.6)
                    local btnLb = tolua.cast(fabuItem:getChildByTag(11),"CCLabelTTF")
                    if btnLb then
                        btnLb:setColor(btnColor)
                    end
                    local fabuBtn=CCMenu:createWithItem(fabuItem)
                    fabuBtn:setTouchPriority(-(self.layerNum-1)*20-4)
                    fabuBtn:setPosition(G_VisibleSizeWidth - 80,posY)
                    cell:addChild(fabuBtn)

                    if allianceTask then
                        descStr,taskIcon = allianceDomainVoApi:getTaskDescAndIcon(allianceTask)
                        showTask = allianceTask
                    else
                        local taskDesc=GetTTFLabelWrap(descStr,fontSize,CCSizeMake(G_VisibleSizeWidth - 180,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
                        taskDesc:setAnchorPoint(ccp(0.5,0))
                        taskDesc:setPosition(ccp((G_VisibleSizeWidth-160)/2,descY))
                        cell:addChild(taskDesc)

                        local taskLb=GetTTFLabel(getlocal("ac_catchmouse_tab2_progress")..getlocal("alliance_info_content"),fontSize)
                        taskLb:setAnchorPoint(ccp(0.5,1))
                        taskLb:setPosition(ccp((G_VisibleSizeWidth-160)/2,scheduleY))
                        cell:addChild(taskLb) 
                        return cell                    
                    end
                else
                    local taskDesc=GetTTFLabelWrap(descStr,fontSize,CCSizeMake(G_VisibleSizeWidth - 20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
                    taskDesc:setAnchorPoint(ccp(0.5,0))
                    taskDesc:setPosition(ccp(G_VisibleSizeWidth/2,descY))
                    cell:addChild(taskDesc)

                    local taskLb=GetTTFLabel(getlocal("ac_catchmouse_tab2_progress")..getlocal("alliance_info_content"),fontSize)
                    taskLb:setAnchorPoint(ccp(0.5,1))
                    taskLb:setPosition(ccp(G_VisibleSizeWidth/2,scheduleY))
                    cell:addChild(taskLb) 
                    return cell
                end
            end
        else
            local taskTb = allianceDomainVoApi:getTaskTb()
            local taskData = taskTb[idx-2]
            if taskData then
                descStr,taskIcon = allianceDomainVoApi:getTaskDescAndIcon(taskData)
                showTask = taskData
                if taskData:checkIfFinished()==false then
                    rewardBtn:setVisible(false)
                    rewardItem:setEnabled(false)
                    viewRewardBtn:setVisible(true)
                    viewRewardItem:setEnabled(true)
                else
                    rewardBtn:setVisible(true)
                    if taskData.isReward == 1 then
                        rewardItem:setEnabled(false)
                    else
                        rewardItem:setEnabled(true)
                    end
                    viewRewardBtn:setVisible(false)
                    viewRewardItem:setEnabled(false)
                end
            end
        end

        if taskIcon then
            taskIcon:setAnchorPoint(ccp(0.5,0.5))
            taskIcon:setScale(90/math.max(taskIcon:getContentSize().width,taskIcon:getContentSize().height))
            taskIcon:setPosition(ccp(70,posY))
            cell:addChild(taskIcon)
        end

        if showTask then
            local taskStr,taskPerColor
            if showTask:checkIfFinished()==false then
                taskPerColor = ccc3(249,78,65)
                if type(showTask.cNum) ~= "table" then
                    taskStr = getlocal("schedule_count",{FormatNumber(showTask.cNum),FormatNumber(showTask.num)})
                else
                    -- taskStr = getlocal("activity_jinjiezhuangbei_1")
                    descY = descY + 22
                    scheduleY = scheduleY + 25
                    local numIndex = 1
                    local numx,numy=120,scheduleY - 30
                    local hadTotal = 0
                    for k,v in pairs(showTask.cNum) do
                        local resName=""
                        if k == "r1" then
                            resName = getlocal("metal")
                        elseif k == "r2" then
                            resName = getlocal("oil")
                        elseif k == "r3" then
                            resName = getlocal("silicon")
                        elseif k == "r4" then
                            resName = getlocal("uranium")
                        end
                        local resNameLb = GetTTFLabel(resName..": ",fontSize)
                        resNameLb:setAnchorPoint(ccp(0,1))
                        resNameLb:setPosition(ccp(numx,numy))
                        cell:addChild(resNameLb)

                        local taskLb=GetTTFLabel(FormatNumber(v),fontSize)
                        taskLb:setAnchorPoint(ccp(0,1))
                        taskLb:setPosition(ccp(numx+resNameLb:getContentSize().width,numy))
                        if numIndex % 2 == 0 then
                            numx = 120
                            numy = numy - 30
                        else
                            numx = 300
                        end
                        cell:addChild(taskLb)
                        if taskPerColor then
                            taskLb:setColor(taskPerColor)
                        end
                        hadTotal = hadTotal + tonumber(v)
                        numIndex = numIndex + 1
                    end
                    taskStr = getlocal("schedule_count",{FormatNumber(hadTotal),FormatNumber(showTask.num)})
                end
                
            else
                taskStr = getlocal("schedule_finish")
                taskPerColor = ccc3(75,226,125)
            end

            local taskLb=GetTTFLabel(taskStr,fontSize)
            taskLb:setAnchorPoint(ccp(0,1))
            taskLb:setPosition(ccp(120,scheduleY))
            cell:addChild(taskLb)
            if taskPerColor then
                taskLb:setColor(taskPerColor)
            end
        end

        if descStr then
            local fsi = fontSize
            local addw=260
            if G_isLongLanguage() then
                fsi=16
                addw=160
            end
            local taskDesc=GetTTFLabelWrap(descStr,fsi,CCSizeMake(G_VisibleSizeWidth - addw,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            taskDesc:setAnchorPoint(ccp(0,0))
            taskDesc:setPosition(ccp(120,descY))
            cell:addChild(taskDesc)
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


function aDTaskDialog:doUserHandler( )
    local btnBg = CCSprite:createWithSpriteFrameName("adBottomBg.png")
    if btnBg==nil then
        btnBg = CCSprite:createWithSpriteFrameName("BlackBg.png")
    end
    btnBg:setAnchorPoint(ccp(0.5,0))
    btnBg:setPosition(ccp(G_VisibleSizeWidth/2,0))
    self.bgLayer:addChild(btnBg)
    -- 商店按钮
    local fontBtn,btnColor = 24,ccc3(205,253,255)
    local function onClickShop()
        PlayEffect(audioCfg.mouseClick)
        allianceShopVoApi:showShopDialog(self.layerNum+1,2,false)
    end
    local shopItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onClickShop,2,getlocal("allianceDomain_shop"),fontBtn,11)
    shopItem:setScale(0.95)
    shopItem:setPosition(ccp(G_VisibleSizeWidth/2,btnBg:getContentSize().height/2))
    local btnLb = tolua.cast(shopItem:getChildByTag(11),"CCLabelTTF")
    if btnLb then
        btnLb:setColor(btnColor)
    end

    local btnMenu=CCMenu:create()

    if allianceDomainVoApi:checkIsDomainWarStart()==true and self.data then
        shopItem:setPosition(ccp(G_VisibleSizeWidth/4,btnBg:getContentSize().height/2))
        -- 驻防部队按钮
        local function onHelpTroopShop()
            PlayEffect(audioCfg.mouseClick)
            allianceDomainVoApi:ShowTroopListSmallDialog(self.layerNum+1,self,self.data)
        end
        local helpTroopItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onHelpTroopShop,2,getlocal("alliance_list_check_info"),fontBtn,11)
        helpTroopItem:setScale(0.95)
        helpTroopItem:setPosition(ccp(G_VisibleSizeWidth*3/4,btnBg:getContentSize().height/2))
        btnLb = tolua.cast(helpTroopItem:getChildByTag(11),"CCLabelTTF")
        if btnLb then
            btnLb:setColor(btnColor)
        end 
        btnMenu:addChild(helpTroopItem)
    end

    btnMenu:addChild(shopItem)
    btnMenu:setPosition(ccp(0,0))
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-3)
    btnBg:addChild(btnMenu)
end

--查看军团任务
function aDTaskDialog:viewTask()
    allianceDomainVoApi:showViewTaskSmallDialog(self.layerNum + 1)
end

--发布军团任务
function aDTaskDialog:releaseTask()
    allianceDomainVoApi:showReleaseTaskSmallDialog(self.layerNum + 1)
end

--刷新任务显示
function aDTaskDialog:refresh()
    if self.tv then
      self.tv:reloadData()
    end
end

function aDTaskDialog:update()
    if self.titleLabel then
        local buildVo = allianceDomainVoApi:getBuildiingVoByBId(self.buildId)
        local titleStr = allianceDomainVoApi:getBuildingNameByType(buildVo.type,buildVo.level)
        self.titleLabel:setString(titleStr)
    end
    local addHp,addDmg = allianceDomainVoApi:getAddHpAndDmg()
    self.dmgValueLb:setString("+"..(string.format("%.2f",addDmg * 100)).."%")
    self.hpValueLb:setString("+"..(string.format("%.2f",addHp * 100)).."%")
end

function aDTaskDialog:tick()
    if self.taskAutoRefreshTime and base.serverTime >= self.taskAutoRefreshTime then
        self.taskAutoRefreshTime = allianceDomainVoApi:getTaskNextRefreshTime()--在这里设置是为了防止tick中重复请求
        local function refreshTask()
            self:refresh()
        end
        allianceDomainVoApi:getTask(callback)
    end
end

function aDTaskDialog:dispose()
    allianceDomainVoApi.taskDialog = nil
    G_rp("public/allianceDomain/allianceDomainImage2")
    G_rp("public/allianceDomain/allianceDomainMiniMap")
    
    -- CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("boatImage/mainUi/activity/acKafkaGift.plist")
    -- CCTextureCache:sharedTextureCache():removeTextureForKey("boatImage/mainUi/activity/acKafkaGift.pvr.ccz")
    
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("boatImage/worldMap/richMineAndLandForm.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("boatImage/worldMap/richMineAndLandForm.png")

    if base.domainTechSwitch==1 then
        spriteController:removePlist("public/domainTech/domainTechImage.plist")
        spriteController:removeTexture("public/domainTech/domainTechImage.pvr.ccz")
    end

    self.buildId = nil
    self.taskAutoRefreshTime = nil
    self.dmgValueLb = nil
    self.hpValueLb = nil
    self.data = nil
    self = nil
end




