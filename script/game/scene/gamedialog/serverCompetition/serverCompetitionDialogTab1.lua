serverCompetitionDialogTab1={}

function serverCompetitionDialogTab1:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
		
	nc.tvHeight = G_VisibleSizeHeight

    nc.taskData = nil
    nc.taskNum = 0 -- tableview的cell数量
    nc.initTime = 0
    
    G_ap("public/allianceDomain/allianceDomainMiniMap")
	return nc
end

function serverCompetitionDialogTab1:init(layerNum,parent)
	self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent
	self:initTopContent()
	return self.bgLayer
end

function serverCompetitionDialogTab1:initTopContent()

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local topBg = CCSprite:create("public/allianceDomain/aD_contentBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    topBg:setAnchorPoint(ccp(0.5,1))
    topBg:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight - 165))
    topBg:setScaleX((G_VisibleSizeWidth-50)/topBg:getContentSize().width)
    self.bgLayer:addChild(topBg)

	self.tvHeight = self.tvHeight-78-83-15

    local descBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10,10,1,1),function()end)
    descBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-80,150))
    descBg:setAnchorPoint(ccp(0.5,1))
    descBg:setPosition(G_VisibleSizeWidth/2,self.tvHeight)
    descBg:setOpacity(0)
    self.bgLayer:addChild(descBg)

    local status,leftTime=serverCompetitionVoApi:getStatusAndTime()
    self.statusLb = GetTTFLabel(getlocal("serverCompetition_status_"..status)..":"..GetTimeStrForFleetSlot(leftTime),G_t5)
    self.statusLb:setAnchorPoint(ccp(0,0.5))
    self.statusLb:setPosition(15,descBg:getContentSize().height-8-self.statusLb:getContentSize().height/2)
    descBg:addChild(self.statusLb)

    base:addNeedRefresh(self)

    local function showInfoHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local tabStr={}
        local cfg = serverCompetitionVoApi:getConfig()
        for i=1,8 do
            if i==4 then
                table.insert(tabStr,getlocal("serverCompetition_info_"..i,{(cfg.givenLimit[1].."~"..cfg.givenLimit[2])}))
            elseif i==5 then
                table.insert(tabStr,getlocal("serverCompetition_info_"..i,{cfg.givenScore}))
            elseif i==6 then
                table.insert(tabStr,getlocal("serverCompetition_info_"..i,{cfg.sGetLimit}))
            elseif i==8 then
                table.insert(tabStr,getlocal("serverCompetition_info_"..i,{cfg.sGiftLimit[1],cfg.sGiftLimit[2],cfg.sGiftLimit[3]}))
            else
                table.insert(tabStr,getlocal("serverCompetition_info_"..i))
            end
        end
        local titleStr=getlocal("activity_des_title")
        local textSize = 23
        if G_getCurChoseLanguage() =="ru" then
            textSize = 20 
        end
        tipShowSmallDialog:showStrInfo(self.layerNum+1,true,true,nil,titleStr,tabStr,nil,textSize)
    end
    local infoItem = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfoHandler)
    infoItem:setAnchorPoint(ccp(1,0.5))
    infoItem:setPosition(descBg:getContentSize().width-15,self.statusLb:getPositionY())
    infoItem:setScale(0.9)

    local infoMenu = CCMenu:createWithItem(infoItem)
    infoMenu:setPosition(0,0)
    infoMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    descBg:addChild(infoMenu,2)

    local descLbTv = G_LabelTableView(CCSizeMake(descBg:getContentSize().width-30,descBg:getContentSize().height-24-self.statusLb:getContentSize().height),getlocal("serverCompetition_desc_content"),G_t4,kCCTextAlignmentLeft)
    descLbTv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    descLbTv:setAnchorPoint(ccp(0,0))
    descLbTv:setPosition(15,8)
    descBg:addChild(descLbTv)

    self.tvHeight = self.tvHeight - descBg:getContentSize().height - 5

    local memberTitleBg = CCSprite:createWithSpriteFrameName("ladder_title_bg.png")
    memberTitleBg:setAnchorPoint(ccp(0.5,1))
    memberTitleBg:setPosition(G_VisibleSizeWidth/2,self.tvHeight)
    self.bgLayer:addChild(memberTitleBg)

    local memberTitleLb = GetTTFLabel(getlocal("serverCompetition_member_title"),G_t5)
    memberTitleLb:setAnchorPoint(ccp(0.5,0.5))
    memberTitleLb:setPosition(memberTitleBg:getContentSize().width/2,memberTitleBg:getContentSize().height/2)
    memberTitleBg:addChild(memberTitleLb)

    self.tvHeight = self.tvHeight - memberTitleLb:getContentSize().height - 15

    local serverList = serverCompetitionVoApi:getJoinServerList()
    local nameBgHeight = 70
    local memberBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10,10,1,1),function()end)
    memberBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-80,nameBgHeight*math.ceil(SizeOfTable(serverList)/2)+20+10*(math.ceil(SizeOfTable(serverList)/2)-1)))
    memberBg:setAnchorPoint(ccp(0.5,1))
    memberBg:setPosition(G_VisibleSizeWidth/2,self.tvHeight-10)
    memberBg:setOpacity(0)
    self.bgLayer:addChild(memberBg)

    for k,v in pairs(serverList) do
        local serverNameBg = CCSprite:createWithSpriteFrameName("serverCompete_server_bg.png")
        serverNameBg:setAnchorPoint(ccp(0,1))
        serverNameBg:setPosition(15+((k-1)%2)*memberBg:getContentSize().width/2,memberBg:getContentSize().height-15-math.floor((k-1)/2)*(nameBgHeight+10))
        memberBg:addChild(serverNameBg)

        local serverNameLb = GetTTFLabelWrap(GetServerNameByID(v),G_t10,CCSizeMake(serverNameBg:getContentSize().width-10,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        serverNameLb:setAnchorPoint(ccp(0.5,0.5))
        serverNameLb:setPosition(getCenterPoint(serverNameBg))
        serverNameBg:addChild(serverNameLb)
    end

    self.tvHeight = self.tvHeight - memberBg:getContentSize().height

    local tvTitleBg=LuaCCScale9Sprite:createWithSpriteFrameName("aD_line3.png",CCRect(260,23,2,2),function()end)
    tvTitleBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 70,tvTitleBg:getContentSize().height))
    tvTitleBg:setAnchorPoint(ccp(0.5,1))
    tvTitleBg:setPosition(G_VisibleSizeWidth/2,self.tvHeight)
    self.bgLayer:addChild(tvTitleBg)

    local tvTitleLb = GetTTFLabel(getlocal("serverCompetition_content_title"),G_t5)
    tvTitleLb:setAnchorPoint(ccp(0.5,0.5))
    tvTitleLb:setPosition(tvTitleBg:getContentSize().width/2,tvTitleBg:getContentSize().height/2)
    tvTitleBg:addChild(tvTitleLb)

    self.tvHeight = self.tvHeight - tvTitleBg:getContentSize().height

    local tvBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10,10,1,1),function()end)
    tvBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-50,self.tvHeight-75))
    tvBg:setAnchorPoint(ccp(0.5,1))
    tvBg:setPosition(G_VisibleSizeWidth/2,self.tvHeight)
    tvBg:setOpacity(0)
    self.bgLayer:addChild(tvBg)

    self.taskData = serverCompetitionVoApi:getTaskTb()
    self.taskNum = SizeOfTable(self.taskData)
    if self.taskNum>0 then
        local function tvHandler(handler,fn,idx,cel)
            if fn=="numberOfCellsInTableView" then
                return self.taskNum
            elseif fn=="tableCellSizeForIndex" then
                return CCSizeMake(G_VisibleSizeWidth-50,100)
            elseif fn=="tableCellAtIndex" then
                local cell=CCTableViewCell:new()
                cell:autorelease()

                local taskKey = self.taskData[idx+1]

                local cellWidth = G_VisibleSizeWidth-50
                local cellHeight = 100
                local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10,10,1,1),function()end)
                backSprie:setContentSize(CCSizeMake(cellWidth-8,94))
                backSprie:setAnchorPoint(ccp(0.5,1))
                backSprie:setTag(1000+idx)
                backSprie:setIsSallow(false)
                backSprie:setTouchPriority(-(self.layerNum-1)*20-1)
                backSprie:setPosition(cellWidth/2,cellHeight-3)
                backSprie:setOpacity(0)
                cell:addChild(backSprie,1)

                local lineSp = LuaCCScale9Sprite:createWithSpriteFrameName("ladder_rank_cell_line.png",CCRect(39, 1, 1, 1),function()end)
                lineSp:setContentSize(CCSizeMake(cellWidth,lineSp:getContentSize().height))
                lineSp:setAnchorPoint(ccp(0.5,0))
                lineSp:setPosition(ccp(cellWidth/2,0))
                cell:addChild(lineSp)

                local taskNameLb = GetTTFLabel(getlocal("serverCompetition_task_name_"..taskKey),G_t4)
                taskNameLb:setAnchorPoint(ccp(0,0.5))
                taskNameLb:setPosition(20,cellHeight/2)
                cell:addChild(taskNameLb,2)

                local function goToHandler()
                    if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                        if G_checkClickEnable()==false then
                            do
                                return
                            end
                        else
                            base.setWaitTime=G_getCurDeviceMillTime()
                        end
                        PlayEffect(audioCfg.mouseClick)
                        serverCompetitionVoApi:goToDialog(self.layerNum+1,taskKey)
                    end
                end
                local goToItem = GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",goToHandler,nil,getlocal("ac_lighttower_tab1_btn2"),G_t5)
                goToItem:setScale(0.8)
                goToItem:setAnchorPoint(ccp(1,0.5))
                goToItem:setPosition(cellWidth-20,cellHeight/2)
                if taskKey=="f2" or taskKey=="f4" then
                    goToItem:setEnabled(false)
                    goToItem:setVisible(false)
                end

                local function showDescHandler()
                    if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                        if G_checkClickEnable()==false then
                            do
                                return
                            end
                        else
                            base.setWaitTime=G_getCurDeviceMillTime()
                        end
                        PlayEffect(audioCfg.mouseClick)
                        serverCompetitionVoApi:showTaskDescSmallDialog(self.layerNum+1,taskKey)
                    end
                end
                local descItem = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showDescHandler)
                descItem:setAnchorPoint(ccp(1,0.5))
                descItem:setPosition(cellWidth-185,cellHeight/2)
                descItem:setScale(0.9)

                local btnMenu = CCMenu:create()
                btnMenu:addChild(goToItem)
                btnMenu:addChild(descItem)
                btnMenu:setPosition(0,0)
                btnMenu:setTouchPriority(-(self.layerNum-1)*20-2)
                cell:addChild(btnMenu,2)
                return cell
            elseif fn=="ccTouchBegan" then
                self.isMoved=false
                return true
            elseif fn=="ccTouchMoved" then
                self.isMoved=true
            elseif fn=="ccTouchEnded"  then
            end
        end
        local hd = LuaEventHandler:createHandler(tvHandler)
        self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(tvBg:getContentSize().width,tvBg:getContentSize().height-10),nil)
        self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
        self.tv:setPosition(ccp(25,tvBg:getPositionY()-tvBg:getContentSize().height+5))
        self.bgLayer:addChild(self.tv)
        self.tv:setMaxDisToBottomOrTop(120)
    else
        local noTaskLb = GetTTFLabel(getlocal("serverCompetition_no_task"),G_t4)
        noTaskLb:setAnchorPoint(ccp(0.5,0.5))
        noTaskLb:setPosition(getCenterPoint(tvBg))
        tvBg:addChild(noTaskLb)
    end

    local tvTitleBg=LuaCCScale9Sprite:createWithSpriteFrameName("aD_line3.png",CCRect(260,23,2,2),function()end)
    tvTitleBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 70,tvTitleBg:getContentSize().height))
    tvTitleBg:setAnchorPoint(ccp(0.5,0.5))
    tvTitleBg:setPosition(G_VisibleSizeWidth/2,55)
    self.bgLayer:addChild(tvTitleBg)

    local serverPointLb = GetTTFLabel(getlocal("serverCompetition_server_point").."：",G_t5)
    serverPointLb:setAnchorPoint(ccp(0,0.5))
    serverPointLb:setPosition(100,55)
    self.bgLayer:addChild(serverPointLb)

    local serverPointValueLb = GetTTFLabel(serverCompetitionVoApi:getMyServerPoint(),G_t5)
    serverPointValueLb:setAnchorPoint(ccp(0,0.5))
    serverPointValueLb:setPosition(serverPointLb:getPositionX()+serverPointLb:getContentSize().width+5,serverPointLb:getPositionY())
    self.bgLayer:addChild(serverPointValueLb)

    local myPointValueLb = GetTTFLabel(serverCompetitionVoApi:getMyPoint(),G_t5)
    myPointValueLb:setAnchorPoint(ccp(1,0.5))
    myPointValueLb:setPosition(G_VisibleSizeWidth-100,serverPointLb:getPositionY())
    self.bgLayer:addChild(myPointValueLb)

    local myPointLb = GetTTFLabel(getlocal("serverwar_my_point"),G_t5)
    myPointLb:setAnchorPoint(ccp(1,0.5))
    myPointLb:setPosition(myPointValueLb:getPositionX()-myPointValueLb:getContentSize().width-5,serverPointLb:getPositionY())
    self.bgLayer:addChild(myPointLb)

    self.initTime = base.serverTime
end

function serverCompetitionDialogTab1:tick()
    if self.statusLb then
    	local status,leftTime=serverCompetitionVoApi:getStatusAndTime()
        self.statusLb:setString(getlocal("serverCompetition_status_"..status)..":"..GetTimeStrForFleetSlot(leftTime))
    end
    if self.initTime and self.initTime>0 then
        if G_isToday(self.initTime)==false then
            self.initTime = base.serverTime
            self.taskData = serverCompetitionVoApi:getTaskTb()
            self.taskNum = SizeOfTable(self.taskData)
            if self.tv then
                self.tv:reloadData()
            end
        end
    end
end

function serverCompetitionDialogTab1:dispose()
    base:removeFromNeedRefresh(self)
	self.tvHeight = nil
    self.taskData = nil
    self.taskNum = nil -- tableview的cell数量
    self.statusLb = nil
    self.tv = nil
	self.bgLayer:removeFromParentAndCleanup(true)
	self.bgLayer = nil
    self.initTime = nil
	self = nil

    G_rp("public/allianceDomain/allianceDomainMiniMap")
end