--成就系统的总览面板
playerAchievement2Dialog=commonDialog:new()

function playerAchievement2Dialog:new(avtIdx,sortIdx,personAvtCfg,serverAvtCfg,parentLayer)
	local nc={
        parentLayer = parentLayer,
        sortIdx = sortIdx,
        personAvtCfg = personAvtCfg,
        serverAvtCfg = serverAvtCfg,

        upBackSprie = nil,
        avtLv=0, --当前成就等级
        avtLevelLb=nil,

        avtRank=0,--当前成就排名
        avtRankLb=nil,

        avtLike=0,--当天点赞
        avtLikeLb=nil,

        avtLayer = nil,
        selectAvtIdx = avtIdx,
        avtNameLb = nil,
        clipperAvt = nil,
        arrowCfg = nil,
        arrowTb = nil,--个人和全服成就展示左右箭头
        avtTvTb={}, --各个模块的显示tableView
        checkBoxTb={},
        selectCup = {},
        maxPage = nil,
        switchFlag=false, --切换成就模块的标识
        refreshFlagTb=nil, --存储各个成就模块是否需要重新刷新的标识
	}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function playerAchievement2Dialog:resetRefreshFlagTb()
    self.refreshFlagTb={}
    if self.sortIdx then
        for k,v in pairs(self.sortIdx) do
            if self.selectAvtIdx==nil or k~=self.selectAvtIdx then
                self.refreshFlagTb[v]=1 --给各个模块设置刷新标识
            end
        end
    end
end

function playerAchievement2Dialog:doUserHandler()
    for k,v in pairs(self.sortIdx) do
        local cup=achievementVoApi:getSelectCup(v)
        self.selectCup[v]=cup
        self.checkBoxTb[v]={}
    end
end

function playerAchievement2Dialog:initTableView()
    self.panelLineBg:setVisible(false)

    local avttype = self.sortIdx[self.selectAvtIdx]

    local bgWidth,bgHeight=630,140
    self.upBackSprie=LuaCCScale9Sprite:createWithSpriteFrameName("avt_infoBg.png",CCRect(79, 43, 1, 1),function () end)
    self.upBackSprie:setContentSize(CCSizeMake(bgWidth,bgHeight))
    self.upBackSprie:setAnchorPoint(ccp(0.5,1))
    self.bgLayer:addChild(self.upBackSprie,3)
    local iconWidth=80
    self.upBackSprie:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-85)
    local avtIconSp=CCSprite:createWithSpriteFrameName("avt_lvBg.png")
    avtIconSp:setAnchorPoint(ccp(0.5,0.5))
    avtIconSp:setPosition(65,bgHeight-avtIconSp:getContentSize().height/2)
    self.upBackSprie:addChild(avtIconSp)

    self.avtLv=achievementVoApi:getAchievementLv()
    self.avtRank=achievementVoApi:getAchievementRank()
    self.avtLike=achievementVoApi:getAchievementLike()

    --成就等级
    local avtLevelLb=GetTTFLabel(self.avtLv,G_t9)
    avtLevelLb:setAnchorPoint(ccp(0.5,0.5))
    avtLevelLb:setPosition(avtIconSp:getPositionX(),avtIconSp:getPositionY()+30)
    self.upBackSprie:addChild(avtLevelLb)
    self.avtLevelLb=avtLevelLb

    local avtLevelLb2=GetTTFLabelWrap(getlocal("achievement_level2"),G_getLS(G_t5,16),CCSizeMake(120,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    -- local avtLevelLb2=GetTTFLabel(getlocal("achievement_level2"),G_t5)
    avtLevelLb2:setAnchorPoint(ccp(0.5,0.5))
    avtLevelLb2:setPosition(avtIconSp:getPositionX(),avtIconSp:getPositionY()-23)
    self.upBackSprie:addChild(avtLevelLb2)

    local rightPosX = 150

    --成就排行
    local avtRankLb=GetTTFLabel(getlocal("achievement_rank",{self.avtRank > 0 and self.avtRank or getlocal("activity_fbReward_rankLow10")}),G_t5)
    avtRankLb:setAnchorPoint(ccp(0,0))
    avtRankLb:setPosition(rightPosX,bgHeight/2 + 15)
    self.upBackSprie:addChild(avtRankLb)
    self.avtRankLb=avtRankLb

    --成就点赞
    local avtLikeLb=GetTTFLabel(getlocal("achievement_like",{self.avtLike}),G_t5)
    avtLikeLb:setAnchorPoint(ccp(0,1))
    avtLikeLb:setPosition(rightPosX,bgHeight/2 - 15)
    self.upBackSprie:addChild(avtLikeLb)
    self.avtLikeLb=avtLikeLb

    --勋章墙
    local function showMedalWall()
        --打开勋章墙面板
        achievementVoApi:showAchievementWallDialog(self.layerNum+1)
    end
    local priority=-(self.layerNum-1)*20-6
    G_createBotton(self.upBackSprie,ccp(120,bgHeight-20),nil,"avt_btnWall.png","avt_btnWall.png","avt_btnWall_down.png",showMedalWall,1,priority)
    

    --个人榜
    local function showRankHandler()
        --打开个人排行榜
        achievementVoApi:showAchievementRankDialog(self.layerNum+1)
    end
    G_createBotton(self.upBackSprie,ccp(bgWidth-125,bgHeight/2),nil,"avt_btnRank.png","avt_btnRank_down.png","avt_btnRank_down.png",showRankHandler,1,priority)

    --分享
    local function shareHandler()
        achievementVoApi:shareAchievement(self.layerNum+1)
    end
    G_createBotton(self.upBackSprie,ccp(bgWidth-40,bgHeight/2),nil,"rebel_shareBtn.png","rebel_shareBtn_down.png","rebel_shareBtn_down.png",shareHandler,1,priority)

    self.avtLayer=CCLayer:create()
    self.bgLayer:addChild(self.avtLayer,2)
    
    local nameBg=CCSprite:createWithSpriteFrameName("aD_bgTitle.png")
    nameBg:setScaleX(630/nameBg:getContentSize().width)
    nameBg:setAnchorPoint(ccp(0.5,1))
    nameBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-240)
    self.avtLayer:addChild(nameBg)

    self.avtNameLb=GetTTFLabel(getlocal("achievement_"..avttype.."_name"),24,true)
    self.avtNameLb:setPosition(ccp(nameBg:getPositionX(),nameBg:getPositionY()-nameBg:getContentSize().height/2))
    self.avtNameLb:setColor(G_ColorYellowPro)
    self.avtLayer:addChild(self.avtNameLb)

    local clipperAvtPosY = nameBg:getPositionY() - nameBg:getContentSize().height
    local avtBgWidth,avtBgHeight=616,math.min(clipperAvtPosY-20,710)
    -- 添加遮罩层
    self.clipperAvt=CCClippingNode:create()
    self.clipperAvt:setContentSize(CCSizeMake(avtBgWidth,avtBgHeight))
    self.clipperAvt:setAnchorPoint(ccp(0.5,1))
    self.clipperAvt:setPosition(G_VisibleSizeWidth/2,clipperAvtPosY)
    local stencil=CCDrawNode:getAPolygon(CCSizeMake(self.clipperAvt:getContentSize().width,self.clipperAvt:getContentSize().height),1,1)
    self.clipperAvt:setStencil(stencil)
    self.avtLayer:addChild(self.clipperAvt,3)

    local forbidUp=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function () end)
    forbidUp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight-clipperAvtPosY-85))
    forbidUp:setAnchorPoint(ccp(0.5,0))
    forbidUp:setOpacity(0)
    forbidUp:setTouchPriority(-(self.layerNum-1)*20-5)
    forbidUp:setPosition(G_VisibleSizeWidth/2,clipperAvtPosY)
    self.avtLayer:addChild(forbidUp,10)

    local forbidDown=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function () end)
    forbidDown:setContentSize(CCSizeMake(G_VisibleSizeWidth,clipperAvtPosY-avtBgHeight))
    forbidDown:setAnchorPoint(ccp(0.5,0))
    forbidDown:setOpacity(0)
    forbidDown:setTouchPriority(-(self.layerNum-1)*20-5)
    forbidDown:setPosition(G_VisibleSizeWidth/2,0)
    self.avtLayer:addChild(forbidDown,10)

    local function rightPageHandler()
        if self.switchFlag==true then
            do return end
        end
        self:rightPageHandler()
    end
    local function leftPageHandler()
        if self.switchFlag==true then
            do return end
        end
        self:leftPageHandler()
    end
    self.arrowTb={}
    local arrowPosY=clipperAvtPosY-avtBgHeight/2
    self.arrowCfg={
        {startPos=ccp(40,arrowPosY),targetPos=ccp(20,arrowPosY),callback=leftPageHandler,angle=180},
        {startPos=ccp(G_VisibleSizeWidth-40,arrowPosY),targetPos=ccp(G_VisibleSizeWidth-20,arrowPosY),callback=rightPageHandler,angle=0}
    }
    for i=1,2 do
        local cfg=self.arrowCfg[i]
        local arrowBtn=GetButtonItem6("avt_arrow1.png",cfg.callback)
        arrowBtn:setRotation(cfg.angle)
        local arrowMenu=CCMenu:createWithItem(arrowBtn)
        arrowMenu:setAnchorPoint(ccp(0.5,0.5))
        arrowMenu:setPosition(cfg.startPos)
        self.avtLayer:addChild(arrowMenu,3)
        arrowMenu:setTouchPriority(-(self.layerNum-1)*20-6)

        local arrowTouchSp=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),cfg.callback)
        arrowTouchSp:setTouchPriority(-(self.layerNum-1)*20-6)
        arrowTouchSp:setAnchorPoint(ccp(0.5,0.5))
        arrowTouchSp:setContentSize(CCSizeMake(60,70))
        arrowTouchSp:setOpacity(0)
        self.avtLayer:addChild(arrowTouchSp,4)

        arrowTouchSp:setPosition(cfg.targetPos)
        local moveTo=CCMoveTo:create(0.5,cfg.targetPos)
        local fadeIn=CCFadeIn:create(0.5)
        local carray=CCArray:create()
        carray:addObject(moveTo)
        carray:addObject(fadeIn)
        local spawn=CCSpawn:create(carray)

        local moveTo2=CCMoveTo:create(0.5,cfg.startPos)
        local fadeOut=CCFadeOut:create(0.5)
        local carray2=CCArray:create()
        carray2:addObject(moveTo2)
        carray2:addObject(fadeOut)
        local spawn2=CCSpawn:create(carray2)

        local seq=CCSequence:createWithTwoActions(spawn2,spawn)
        arrowMenu:runAction(CCRepeatForever:create(seq))

        self.arrowTb[i]={arrowTouchSp,arrowMenu}
    end

    self.checkBoxTb[avttype]={}
    self.avtLayer:setPosition(0,0)

    if self.avtTvTb[self.selectAvtIdx]==nil then
        self.avtTvTb[self.selectAvtIdx]=self:initAvtContent(avttype)
    end
    for k,v in pairs(self.avtTvTb) do
        if k==self.selectAvtIdx then
            self.avtTvTb[k]:setPosition(0,0)
            self.avtTvTb[k]:setVisible(true)
        else
            self.avtTvTb[k]:setPosition(999,0)
            self.avtTvTb[k]:setVisible(false)
        end
    end
    local flag=0
    self.maxPage=0
    for k,v in pairs(self.sortIdx) do
        flag=achievementVoApi:getAvtModuleUnlockFlag(v)
        if flag==1 then
            self.maxPage=self.maxPage+1
        end
    end
    self:updateArrow()
end

function playerAchievement2Dialog:switchEnd()
    local avttype=self.sortIdx[self.selectAvtIdx]
    local avtNameStr=getlocal("achievement_"..avttype.."_name")
    self.avtNameLb:setString(avtNameStr)

    self.switchFlag=false
    --切换成就也完成后如果有数据刷新了，则刷新一下
    local moduleId=self.sortIdx[self.selectAvtIdx]
    if self.refreshFlagTb and self.refreshFlagTb[moduleId] and self.refreshFlagTb[moduleId]==1 then
        local avtTv=self.avtTvTb[self.selectAvtIdx]
        if avtTv then
            local recordPoint=avtTv:getRecordPoint()
            avtTv:reloadData()
            avtTv:recoverToRecordPoint(recordPoint)
        end
        self.refreshFlagTb[moduleId]=0
    end
    self:updateArrow()
end

function playerAchievement2Dialog:initAvtContent(avttype)
    local personAvts,serverAvts=self.personAvtCfg[avttype],self.serverAvtCfg[avttype]
    local pavtNum,savtNum=SizeOfTable(personAvts),SizeOfTable(serverAvts) --成就线的个数
    local tvWidth,tvHeight=self.clipperAvt:getContentSize().width,self.clipperAvt:getContentSize().height
    local cellHeightTb={60+(math.floor(pavtNum/3)+(pavtNum%3>0 and 1 or 0))*260,60+(math.floor(savtNum/3)+(savtNum%3>0 and 1 or 0))*260}
    local avtTv
    local function avtHandler(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return 2
        elseif fn=="tableCellSizeForIndex" then
            local tmpSize=CCSizeMake(tvWidth,cellHeightTb[idx+1])
            return  tmpSize
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local cellWidth,cellHeight=tvWidth,cellHeightTb[idx+1]
            local avtNum=(idx==0) and pavtNum or savtNum
            avtNum=(math.floor(avtNum/3)+(avtNum%3>0 and 1 or 0))*3
            local titleStr=(idx==0) and getlocal("achievement_person_svt") or getlocal("achievement_server_svt")
            local avtscfg=(idx==0) and personAvts or serverAvts

            local titleBg = CCSprite:createWithSpriteFrameName("aD_bgLight.png")
            titleBg:setAnchorPoint(ccp(0.5,0))
            titleBg:setPosition(ccp(cellWidth/2,cellHeight-30))
            cell:addChild(titleBg)

            local titleLb = GetTTFLabelWrap(titleStr,G_t5,CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter,"Helvetica-bold")
            titleLb:setAnchorPoint(ccp(0.5,0.5))
            titleLb:setPosition(getCenterPoint(titleBg))
            titleBg:addChild(titleLb)

            local spaceX,iconWidth,iconHeight=12,190,260
            local firstPosX=(cellWidth-2*spaceX-3*iconWidth)/2
            for i=1,avtNum do
                local avtSp    
                local avtcfg=avtscfg[i]
                if avtcfg==nil then --该成就不存在的话，敬请期待
                    avtSp=achievementVoApi:getAvtShowIcon(idx+1)
                else
                    local avtId=avtcfg
                    local function touchHandler()
                        if avtTv and avtTv:getScrollEnable()==true and avtTv:getIsScrolled()==false then
                            local function realTouch() --显示成就线成就详情
                                achievementVoApi:showAvtDetailDialog(idx+1,avtId,self.layerNum+1,self)
                            end
                            G_touchedItem(avtSp,realTouch,0.8)
                        end
                    end
                    avtSp=achievementVoApi:getAvtShowIcon(idx+1,avtId,nil,nil,touchHandler)
                    local stateStr,fontSize="",G_t12
                    local flag=achievementVoApi:isActivateByAvtId(idx+1,avtId)
                    if flag==true then --可激活
                        stateStr,fontSize=getlocal("achievement_isActivate"),G_t13
                    else
                        local gtime=achievementVoApi:getActivateTimeByAvtId(idx+1,avtId)
                        if gtime>0 then
                            stateStr=getlocal("achievement_getTime",{G_getDataTimeStr(gtime,true,true)})
                            fontSize=G_t6
                        end
                    end
                    local stateLb=GetTTFLabelWrap(stateStr,fontSize,CCSizeMake(iconWidth,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                    stateLb:setPosition(iconWidth/2,25)
                    avtSp:addChild(stateLb)

                    local function onSelect(object,fn,tag)
                        if avtTv and avtTv:getScrollEnable()==true and avtTv:getIsScrolled()==false then
                            if G_checkClickEnable()==false then
                                do
                                    return
                                end
                            else
                                base.setWaitTime=G_getCurDeviceMillTime()
                            end
                            local flag=achievementVoApi:isCupCanSelect(idx+1,avtId) --是否可以选择该成就线的奖杯来显示
                            if flag==false then
                                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0,0,400,350),CCRect(168,86,10,10),getlocal("achievement_cup_disselect"),28)
                                do return end
                            end
                            if self.selectCup and self.selectCup[avttype] then
                                local cup=self.selectCup[avttype]
                                if cup[1]==(idx+1) and cup[2]==avtId then
                                    -- print("do not select same cup!!!")
                                    do return end
                                end
                            end
                            local function selectCallBack()
                                self.selectCup[avttype]={idx+1,avtId}
                                if self.checkBoxTb[avttype] then
                                    for k,v in pairs(self.checkBoxTb[avttype]) do
                                        for kk,vv in pairs(v) do
                                            local checkBox,uncheckBox=vv[1],vv[2]
                                            if checkBox and uncheckBox and tolua.cast(checkBox,"LuaCCSprite") and tolua.cast(uncheckBox,"LuaCCSprite") then
                                                if k==(idx+1) and kk==avtId then
                                                    checkBox:setVisible(true)
                                                    uncheckBox:setVisible(false)
                                                else
                                                    checkBox:setVisible(false)
                                                    uncheckBox:setVisible(true)
                                                end
                                            end
                                        end
                                    end
                                end
                                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0,0,400,350),CCRect(168,86,10,10),getlocal("achievement_cup_replace_tip"),28)
                                --替换显示后刷新显示
                                if self.parentLayer and self.parentLayer.showModels then
                                    self.parentLayer:showModels()
                                end
                            end
                            achievementVoApi:socketAchievementCup(1,avtId,idx+1,nil,selectCallBack)
                        end
                    end
                    local selectFlag=achievementVoApi:isCupCanSelect(idx+1,avtId)
                    if selectFlag==true then
                        local checkBoxSp=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10,10,1,1),onSelect)
                        checkBoxSp:setTouchPriority(-(self.layerNum-1)*20-5)
                        checkBoxSp:setContentSize(CCSizeMake(50,50))
                        checkBoxSp:setOpacity(0)
                        checkBoxSp:setPosition(iconWidth-25,75)
                        avtSp:addChild(checkBoxSp,3)
        
                        local function nilFunc()
                        end
                        local checkBox=LuaCCSprite:createWithSpriteFrameName("LegionCheckBtn.png",nilFunc)
                        checkBox:setPosition(getCenterPoint(checkBoxSp))
                        checkBox:setScale(0.6)
                        checkBoxSp:addChild(checkBox)
                        local uncheckBox=LuaCCSprite:createWithSpriteFrameName("LegionCheckBtnUn.png",nilFunc)
                        uncheckBox:setPosition(getCenterPoint(checkBoxSp))
                        uncheckBox:setScale(0.6)
                        checkBoxSp:addChild(uncheckBox)
                        if self.checkBoxTb[avttype][idx+1]==nil then
                            self.checkBoxTb[avttype][idx+1]={}
                        end
                        self.checkBoxTb[avttype][idx+1][avtId]={checkBox,uncheckBox}

                        if self.selectCup and self.selectCup[avttype] then
                            local cup=self.selectCup[avttype]
                            if cup[1]==(idx+1) and cup[2]==avtId then
                                checkBox:setVisible(true)
                                uncheckBox:setVisible(false)
                            end
                        end
                    end

                    --是否可以激活领奖
                    if flag==true then
                        local scale=0.4
                        local rewardSp=CCSprite:createWithSpriteFrameName("giftBox.png")
                        rewardSp:setScale(scale)
                        rewardSp:setPosition(iconWidth-rewardSp:getContentSize().width*scale/2+10,iconHeight-rewardSp:getContentSize().height*scale/2+10)
                        avtSp:addChild(rewardSp,3)

                        G_addShake(rewardSp) --礼包晃动
                    end
                end
                avtSp:setPosition(firstPosX+(2*i-1)/2*iconWidth+(i-1)*spaceX,cellHeight-iconHeight/2-40)
                avtSp:setTouchPriority(-(self.layerNum-1)*20-4)
                cell:addChild(avtSp)
            end

            return cell
        elseif fn=="ccTouchBegan" then
               return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded" then
        end
    end

    local function callBack(...)
       return avtHandler(...)
    end
    local hd=LuaEventHandler:createHandler(callBack)
    avtTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(tvWidth,tvHeight),nil)
    avtTv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    avtTv:setMaxDisToBottomOrTop(80)
    self.clipperAvt:addChild(avtTv)

    return avtTv
end

function playerAchievement2Dialog:updateArrow()
    -- print("~~~~~~```is here updateArrow ?? ", self.selectAvtIdx,self.maxPage)
    if self.arrowTb and type(self.arrowTb) == "table" then
        for i=1,2 do
            local arrowTouchSp = self.arrowTb[i][1]
            local arrowMenu = self.arrowTb[i][2]
            local cfg = self.arrowCfg[i]
            if self.maxPage<=1 or (i == 1 and self.selectAvtIdx == 1) or (i == 2 and self.selectAvtIdx == self.maxPage) then
                if arrowMenu:isVisible() == true then 
                    if i == 1 then
                        arrowTouchSp:setPosition(ccp(-100,cfg.targetPos.y))
                    else
                        arrowTouchSp:setPosition(ccp(G_VisibleSizeWidth+100,cfg.targetPos.y))
                    end
                    arrowMenu:stopAllActions()
                    arrowMenu:setVisible(false)
                end
            elseif arrowMenu:isVisible() == false then
                arrowTouchSp:setPosition(cfg.targetPos)
                arrowMenu:setVisible(true)
                arrowMenu:setPosition(cfg.startPos)
                local moveTo=CCMoveTo:create(0.5,cfg.targetPos)
                local fadeIn=CCFadeIn:create(0.5)
                local carray=CCArray:create()
                carray:addObject(moveTo)
                carray:addObject(fadeIn)
                local spawn=CCSpawn:create(carray)

                local moveTo2=CCMoveTo:create(0.5,cfg.startPos)
                local fadeOut=CCFadeOut:create(0.5)
                local carray2=CCArray:create()
                carray2:addObject(moveTo2)
                carray2:addObject(fadeOut)
                local spawn2=CCSpawn:create(carray2)

                local seq=CCSequence:createWithTwoActions(spawn2,spawn)
                arrowMenu:runAction(CCRepeatForever:create(seq))
            end
        end
    end
end

function playerAchievement2Dialog:leftPageHandler()
    if self.selectAvtIdx<=1 then
        do return end
    end
    local curAvtTv=self.avtTvTb[self.selectAvtIdx]
    if self.selectAvtIdx>1 then
        self.selectAvtIdx=self.selectAvtIdx-1
    end
    local tvWidth=self.clipperAvt:getContentSize().width
    local leftAvtPosX,centerAvtPosX,rightAvtPosX=-tvWidth,0,tvWidth
    self.switchFlag=true
    local newAvtTv=self.avtTvTb[self.selectAvtIdx]
    if newAvtTv==nil then
        newAvtTv=self:initAvtContent(self.sortIdx[self.selectAvtIdx])
        self.avtTvTb[self.selectAvtIdx]=newAvtTv
    end
    newAvtTv:setPosition(leftAvtPosX,0)
    newAvtTv:setVisible(true)

    local mt=0.5
    local moveTo1=CCMoveTo:create(mt,ccp(rightAvtPosX,0))
    local moveTo2=CCMoveTo:create(mt,ccp(centerAvtPosX,0))
    local function moveEnd()
       curAvtTv:setVisible(false)
       self:switchEnd()
    end
    curAvtTv:runAction(moveTo1)
    newAvtTv:runAction(CCSequence:createWithTwoActions(moveTo2,CCCallFunc:create(moveEnd)))
end

function playerAchievement2Dialog:rightPageHandler()
    if self.selectAvtIdx>=self.maxPage then
        do return end
    end
    local curAvtTv=self.avtTvTb[self.selectAvtIdx]
    if self.selectAvtIdx<self.maxPage then
        self.selectAvtIdx=self.selectAvtIdx+1
    end
    local tvWidth=self.clipperAvt:getContentSize().width
    local leftAvtPosX,centerAvtPosX,rightAvtPosX=-tvWidth,0,tvWidth
    self.switchFlag=true
    local newAvtTv=self.avtTvTb[self.selectAvtIdx]
    if newAvtTv==nil then
        newAvtTv=self:initAvtContent(self.sortIdx[self.selectAvtIdx])
        self.avtTvTb[self.selectAvtIdx]=newAvtTv
    end
    newAvtTv:setPosition(rightAvtPosX,0)
    newAvtTv:setVisible(true)

    local mt=0.5
    local moveTo1=CCMoveTo:create(mt,ccp(leftAvtPosX,0))
    local moveTo2=CCMoveTo:create(mt,ccp(centerAvtPosX,0))
    local function moveEnd()
       curAvtTv:setVisible(false)
       self:switchEnd()
    end
    curAvtTv:runAction(moveTo1)
    newAvtTv:runAction(CCSequence:createWithTwoActions(moveTo2,CCCallFunc:create(moveEnd)))
    
end

function playerAchievement2Dialog:refresh(sortIdx)
    if self then
        local curLv=achievementVoApi:getAchievementLv()
        local curRank=achievementVoApi:getAchievementRank()
        local curLike=achievementVoApi:getAchievementLike()

        if self.avtLv and curLv~=self.avtLv then --等级发生变化时刷新等级相关
            self.avtLv=curLv
            if self.avtLevelLb and tolua.cast(self.avtLevelLb,"CCLabelTTF") then
                self.avtLevelLb:setString(tostring(self.avtLv))
            end
        end
        if self.avtRank and curRank ~= self.avtRank then
            self.avtRank=curRank
            if self.avtRankLb and tolua.cast(self.avtRankLb,"CCLabelTTF") then
                self.avtRankLb:setString(getlocal("achievement_rank",{self.avtRank > 0 and self.avtRank or getlocal("activity_fbReward_rankLow10")}))
            end
        end

        if self.avtLike and curLike ~= self.avtLike then
            self.avtLike=curLike
            if self.avtLikeLb and tolua.cast(self.avtLikeLb,"CCLabelTTF") then
                self.avtLikeLb:setString(getlocal("achievement_like",{self.avtLike}))
            end
        end

        if sortIdx then
            local avttype = self.sortIdx[self.selectAvtIdx]
            self.sortIdx = sortIdx
            local flag=0
            local maxPage=0
            local avtNewIndex = 0
            for k,v in pairs(self.sortIdx) do
                flag=achievementVoApi:getAvtModuleUnlockFlag(v)
                if flag==1 then
                    maxPage=maxPage+1
                end
                if v == avttype then
                    avtNewIndex = k
                end
            end
            -- print("~~~~~~~~~refresh: ", avttype, self.selectAvtIdx, avtNewIndex, maxPage, self.maxPage)
            if self.maxPage and maxPage ~= self.maxPage and self.avtTvTb then--有新解锁的模块
                self.maxPage = maxPage
                for k,v in pairs(self.avtTvTb) do
                    if v then
                        v:removeFromParentAndCleanup(true)
                        v = nil
                    end
                    self.avtTvTb = nil
                end
                self.avtTvTb = {}
                --刷新当前打开的成就模块页面
                self.avtTvTb[avtNewIndex]=self:initAvtContent(avttype)
                self.avtTvTb[avtNewIndex]:setPosition(0,0)
                self.avtTvTb[avtNewIndex]:setVisible(true)

                self.selectAvtIdx = avtNewIndex

                self:switchEnd()
            elseif self.selectAvtIdx and self.selectAvtIdx>0 and self.avtTvTb then
                local avtTv=self.avtTvTb[self.selectAvtIdx]
                if avtTv then
                    local recordPoint=avtTv:getRecordPoint()
                    avtTv:reloadData()
                    avtTv:recoverToRecordPoint(recordPoint)
                end 
            end
        end
    end
end


function playerAchievement2Dialog:dispose()
    if self.parentLayer then
        self.parentLayer:clearDialog2()
        self.parentLayer = nil
    end

    self.avtLayer = nil
    self.selectAvtIdx = nil
    self.avtNameLb = nil
    self.clipperAvt = nil
    self.arrowCfg = nil
    if self.arrowTb then
        for k,v in pairs(self.arrowTb) do
            if v and v[2] then
                v[2]:stopAllActions()
                v = nil
            end
        end
        self.arrowTb = nil--个人和全服成就展示左右箭头
    end
    self.avtTvTb=nil --各个模块的显示tableView
    self.checkBoxTb=nil
    self.selectCup = nil
    self.maxPage = nil
    self.switchFlag=nil --切换成就模块的标识
    self.refreshFlagTb=nil --存储各个成就模块是否需要重新刷新的标识

    self.sortIdx = nil
    self.personAvtCfg = nil
    self.serverAvtCfg = nil
end