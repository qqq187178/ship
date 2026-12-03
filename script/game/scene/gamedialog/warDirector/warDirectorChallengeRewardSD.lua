-- 战争指挥部 军团积分奖励小面板
warDirectorChallengeRewardSD=smallDialog:new()

function warDirectorChallengeRewardSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogHeight = G_VisibleSizeHeight-350
    nc.dialogWidth = G_VisibleSizeWidth-40
    nc.selectTabIdx = 1

    return nc
end

function warDirectorChallengeRewardSD:init(layerNum,parent,closeCallBack)
	self.layerNum=layerNum
    self.parent = parent
	local function nilFunc()
	end

    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),nilFunc)
    self.bgLayer:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-2)

    self.dialogLayer=CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer,2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    self:show()

    local function closeHandler()
        self:close()
        if closeCallBack then
            closeCallBack()
        end
    end

    local function close()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
		PlayEffect(audioCfg.mouseClick)
        closeHandler()
	end
	local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil)
	closeBtnItem:setScale(1.1)
    closeBtnItem:setAnchorPoint(CCPointMake(1,1))
    closeBtnItem:setPosition(ccp(self.dialogWidth-2,self.dialogHeight+5))
         
	self.closeBtn = CCMenu:createWithItem(closeBtnItem)
	self.closeBtn:setTouchPriority(-(layerNum-1)*20-6)
	self.closeBtn:setPosition(0,0)
	self.bgLayer:addChild(self.closeBtn)
    
    local titleLb=GetTTFLabel(getlocal("allianceDomain_war_reward_1"),26)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
    self.bgLayer:addChild(titleLb)
    titleLb:setColor(ccc3(183,247,255))

    self:initContent()

    local forbidSpTop = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    forbidSpTop:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    forbidSpTop:setOpacity(0)
    forbidSpTop:setAnchorPoint(ccp(0.5,0))
    forbidSpTop:setPosition(G_VisibleSizeWidth/2,self.contentBg:getPositionY()-115)
    forbidSpTop:setTouchPriority(-(self.layerNum-1)*20-5)
    self.bgLayer:addChild(forbidSpTop,1)

    local forbidSpBottom = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    forbidSpBottom:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    forbidSpBottom:setOpacity(0)
    forbidSpBottom:setAnchorPoint(ccp(0.5,1))
    forbidSpBottom:setPosition(G_VisibleSizeWidth/2,self.contentBg:getPositionY()-self.contentBg:getContentSize().height)
    forbidSpBottom:setTouchPriority(-(self.layerNum-1)*20-5)
    self.bgLayer:addChild(forbidSpBottom,1)

    local bottomDescLb = GetTTFLabelWrap(getlocal("warDirect_challengeResetPrompt"),G_t15,CCSizeMake(self.dialogWidth-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    bottomDescLb:setAnchorPoint(ccp(0.5,0.5))
    bottomDescLb:setPosition(self.dialogWidth/2,30)
    self.bgLayer:addChild(bottomDescLb)

    --遮罩层
    local touchLayer = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    touchLayer:setTouchPriority(-(layerNum-1)*20-1)
    touchLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchLayer:setOpacity(180)
    touchLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchLayer,1)

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))

    base:addNeedRefresh(self)
end

function warDirectorChallengeRewardSD:initContent()

    if self.contentBg then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end

    self.contentBg =LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    self.contentBg:setContentSize(CCSizeMake(self.dialogWidth-4,self.dialogHeight-60-50))
    self.contentBg:ignoreAnchorPointForPosition(false)
    self.contentBg:setAnchorPoint(ccp(0.5,1))
    self.contentBg:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-50))
    self.bgLayer:addChild(self.contentBg)

    local bgWidth = self.contentBg:getContentSize().width
    local bgHeight = self.contentBg:getContentSize().height

    local tvLayerTb = {}
    local tabItemTb = {}
    local function onClickTab(tag)
        PlayEffect(audioCfg.mouseClick)
        if self.selectTabIdx~=tag then
            for k,v in pairs(tabItemTb) do
                if v:getTag()==tag then
                    v:setEnabled(false)
                    self.selectTabIdx=tabIdx
                    local tabBtnLabel=tolua.cast(v:getChildByTag(31),"CCLabelTTF")
                    tabBtnLabel:setColor(G_tabTitleColorSelected)
                else
                    v:setEnabled(true)
                    local tabBtnLabel=tolua.cast(v:getChildByTag(31),"CCLabelTTF")
                    tabBtnLabel:setColor(G_tabTitleColorUnselected)
                end
            end
            for k,v in pairs(tvLayerTb) do
                if k==tag then
                    v:setPositionX(0)
                    v:setVisible(true)
                else
                    v:setPositionX(-99999)
                    v:setVisible(false)
                end
            end
        end
    end

    local tabMenu = CCMenu:create()
    for k=1,2 do
        local tabItem = CCMenuItemImage:create("aD_btn2.png", "aD_btn2Down.png","aD_btn2Down.png")
        tabItem:registerScriptTapHandler(onClickTab)
        if k==1 then
            tabItem:setAnchorPoint(ccp(1,1))
        else
            tabItem:setAnchorPoint(ccp(0,1))
        end
        local tabItemScale = (bgWidth/2-5)/tabItem:getContentSize().width
        tabItem:setScaleX(tabItemScale)
        tabItem:setPosition(bgWidth/2+math.pow(-1,k),bgHeight-5)
        tabMenu:addChild(tabItem)
        tabItem:setTag(k)
        tabItemTb[k] = tabItem
        if k==self.selectTabIdx then
            tabItem:setEnabled(false)
        end

        local lb=GetTTFLabelWrap(getlocal("warDirect_challengeRewardTab"..k),G_getLS(22,18),CCSizeMake(tabItem:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        lb:setPosition(getCenterPoint(tabItem))
        tabItem:addChild(lb,1)
        lb:setScaleX(1/tabItemScale)
        lb:setTag(31)
        if k~=self.selectTabIdx then
            lb:setColor(G_tabTitleColorUnselected)
        else
            lb:setColor(G_tabTitleColorSelected)
        end

        local layerBg = CCLayer:create()
        layerBg:setContentSize(CCSizeMake(bgWidth,tabItem:getPositionY()-tabItem:getContentSize().height))
        layerBg:setAnchorPoint(ccp(0,0))
        if k==self.selectTabIdx then
            layerBg:setPosition(0,0)
        else
            layerBg:setPosition(-9999,0)
            layerBg:setVisible(false)
        end
        self.contentBg:addChild(layerBg)
        tvLayerTb[k] = layerBg

        local tvTitleBg = CCSprite:createWithSpriteFrameName("aD_bgLight.png")
        tvTitleBg:setAnchorPoint(ccp(0.5,1))
        tvTitleBg:setPosition(bgWidth/2,layerBg:getContentSize().height-35)
        layerBg:addChild(tvTitleBg)

        local posXTb = {80,300,500}
        local widthTb = {100,300,150}
        if k==1 then

            local tvTitleLb = GetTTFLabelWrap(getlocal("warDirect_challengeRewardTitle1",{warDirectorVoApi:getChallengeAPoint()}),G_getLS(23,20),CCSizeMake(tvTitleBg:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            tvTitleLb:setAnchorPoint(ccp(0.5,0.5))
            tvTitleLb:setPosition(tvTitleBg:getContentSize().width/2,tvTitleBg:getContentSize().height/2+7)
            tvTitleBg:addChild(tvTitleLb)

            local function showInfoHandler()
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                local strTb = {
                    getlocal("warDirect_aPointRewardInfo1"),
                    getlocal("warDirect_aPointRewardInfo2",{warDirectorCfg.main.scoreNeed}),
                    getlocal("warDirect_aPointRewardInfo3"),
                }
                tipShowSmallDialog:showStrInfo(self.layerNum+1,true,true,nil,getlocal("ladder_help_subtitle_1_2"),strTb,nil,23)
            end
            local infoItem = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfoHandler)
            infoItem:setAnchorPoint(ccp(0.5,0.5))
            infoItem:setPosition(tvTitleBg:getContentSize().width+20,tvTitleBg:getContentSize().height-3)
            infoItem:setScale(0.9)
            local btnMenu = CCMenu:createWithItem(infoItem)
            btnMenu:setPosition(0,0)
            btnMenu:setTouchPriority(-(self.layerNum-1)*20-6)
            tvTitleBg:addChild(btnMenu)
        else
            local headStrTb = {getlocal("alliance_scene_rank"),getlocal("alliance_scene_button_member"),getlocal("serverwar_point")}
            for k,v in pairs(headStrTb) do
                local headLb = GetTTFLabelWrap(v,G_getLS(G_t4,16),CCSizeMake(widthTb[k],0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                headLb:setAnchorPoint(ccp(0.5,0.5))
                headLb:setPosition(posXTb[k],tvTitleBg:getPositionY()-tvTitleBg:getContentSize().height/2+7)
                headLb:setColor(G_subTitleColor)
                layerBg:addChild(headLb)
            end
        end

        local list = k==1 and warDirectorCfg.alliance or warDirectorVoApi:getMemberPointRank()
        local tvNum = SizeOfTable(list)
        local cellWidth = bgWidth
        local cellHeight = k==1 and 160 or 80
        local listTv = nil
        local function showStoneTvCallBack(handler,fn,idx,cel)
            if fn=="numberOfCellsInTableView" then
                return tvNum
            elseif fn=="tableCellSizeForIndex" then
                return CCSizeMake(cellWidth,cellHeight)
            elseif fn=="tableCellAtIndex" then
                local cell=CCTableViewCell:new()
                cell:autorelease()

                local index = idx+1
                if k==1 then

                    local cellData = list[index]

                    local headerBg = CCSprite:createWithSpriteFrameName("ladder_shop_name_bg.png")
                    headerBg:setAnchorPoint(ccp(0,1))
                    headerBg:setPosition(0,cellHeight)
                    cell:addChild(headerBg)

                    local headerLb = GetTTFLabelWrap(getlocal("warDirect_point",{cellData.scoreNeed}),G_getLS(G_t5,16),CCSizeMake(headerBg:getContentSize().width,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                    headerLb:setAnchorPoint(ccp(0,0.5))
                    headerLb:setPosition(20,headerBg:getContentSize().height/2)
                    headerBg:addChild(headerLb)

                    local rewardCfg = cellData.r
                    rewardCfg = FormatItem(rewardCfg)
                    local rewardNum = #rewardCfg
                    local posXTb = G_getIconSequencePosx(1,120,20,rewardNum)
                    for kk,vv in pairs(rewardCfg) do
                        local iconSp = G_getItemIcon(vv,95,true,self.layerNum+1,nil,nil,nil,nil,nil,true)
                        iconSp:setAnchorPoint(ccp(0,0.5))
                        iconSp:setPosition(posXTb[kk],(cellHeight-40)/2)
                        iconSp:setTouchPriority(-(self.layerNum-1)*20-3)
                        cell:addChild(iconSp)
                    end

                    local pointTotal = warDirectorVoApi:getChallengeAPoint()

                    local function getRewardHandler()
                        if listTv and listTv:getScrollEnable()==true and listTv:getIsScrolled()==false then
                            if G_checkClickEnable()==false then
                                do return end
                            else
                                base.setWaitTime=G_getCurDeviceMillTime()
                            end
                            PlayEffect(audioCfg.mouseClick)
                            if warDirectorVoApi:getChallengePoint()<warDirectorCfg.main.scoreNeed then
                                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("warDirect_challengePointRewardPrompt",{warDirectorCfg.main.scoreNeed}),28)
                                do return end
                            end
                            local function requestCallBack(fn,data)
                                local ret,sData=base:checkServerData(data)
                                if ret==true then
                                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
                                    if self.bgLayer and listTv then
                                        local recordPoint=listTv:getRecordPoint()
                                        listTv:reloadData()
                                        listTv:recoverToRecordPoint(recordPoint)
                                    end
                                    if self.parent and self.parent.updateRewardTip then
                                        self.parent:updateRewardTip()
                                    end
                                end
                            end
                            socketHelper:warDirectorAPointReward(requestCallBack,index)
                        end
                    end
                    local rewardFlag = warDirectorVoApi:getAPointRewardFlag(index)
                    local btnStr = getlocal("daily_scene_get")
                    if rewardFlag==1 then
                        btnStr = getlocal("activity_hadReward")
                    end
                    local getRewardItem=GetButtonItem("aD_btn.png","aD_btnDown.png","aD_btnDown.png",getRewardHandler,nil,btnStr,G_getLS(22,16))
                    getRewardItem:setAnchorPoint(ccp(1,0.5))
                    getRewardItem:setPosition(cellWidth-25,(cellHeight-40)/3)
                    getRewardItem:setScale(1.15)

                    if pointTotal<cellData.scoreNeed or rewardFlag==1 then
                        getRewardItem:setEnabled(false)
                    end

                    local btnMenu = CCMenu:createWithItem(getRewardItem)
                    btnMenu:setPosition(0,0)
                    btnMenu:setTouchPriority(-(self.layerNum-1)*20-3)
                    cell:addChild(btnMenu)

                    local leftNum,MaxNum = warDirectorVoApi:getaPointRewardLeftAndMax(index)
                    local leftNumLb = GetTTFLabelWrap(leftNum.."/"..MaxNum,G_t5,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
                    leftNumLb:setAnchorPoint(ccp(0.5,0))
                    leftNumLb:setPosition(getRewardItem:getPositionX()-getRewardItem:getContentSize().width*getRewardItem:getScale()/2,getRewardItem:getPositionY()+getRewardItem:getContentSize().height*getRewardItem:getScale()/2+8)
                    cell:addChild(leftNumLb)
                    if leftNum<=0 then
                        leftNumLb:setColor(G_ColorRedFlower)
                    end
                else
                    local infoVo = list[index]
                    if infoVo then
                        local indexLb = GetTTFLabelWrap(index,G_getLS(G_t5,20),CCSizeMake(widthTb[1],0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                        indexLb:setAnchorPoint(ccp(0.5,0.5))
                        indexLb:setPosition(posXTb[1],cellHeight/2)
                        cell:addChild(indexLb)

                        local nameLb = GetTTFLabelWrap(allianceMemberVoApi:getMemberNameByUid(infoVo[1]),G_getLS(G_t5,18),CCSizeMake(widthTb[2],0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                        nameLb:setAnchorPoint(ccp(0.5,0.5))
                        nameLb:setPosition(posXTb[2],cellHeight/2)
                        cell:addChild(nameLb)

                        local pointLb = GetTTFLabelWrap(FormatNumber(tonumber(infoVo[2])),G_getLS(G_t5,18),CCSizeMake(widthTb[3],0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                        pointLb:setAnchorPoint(ccp(0.5,0.5))
                        pointLb:setPosition(posXTb[3],cellHeight/2)
                        cell:addChild(pointLb)

                        local lineSp=CCSprite:createWithSpriteFrameName("aD_line.png")
                        lineSp:setScaleX((cellWidth-10)/lineSp:getContentSize().width)
                        lineSp:setAnchorPoint(ccp(0.5,0))
                        lineSp:setPosition(cellWidth/2,0)
                        cell:addChild(lineSp)
                    end
                end

                return cell
            elseif fn=="ccTouchBegan" then
                return true
            elseif fn=="ccTouchMoved" then
            elseif fn=="ccTouchEnded"  then
            end
        end
        local hd1= LuaEventHandler:createHandler(showStoneTvCallBack)
        local tvHeight = tvTitleBg:getPositionY()-tvTitleBg:getContentSize().height-15
        listTv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(cellWidth,tvHeight),nil)
        listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
        listTv:setAnchorPoint(ccp(0,0))
        listTv:setPosition(ccp(0,0))
        listTv:setMaxDisToBottomOrTop(80)
        layerBg:addChild(listTv,2)

        if tvNum<=0 then
            local noCellLb=GetTTFLabelWrap(getlocal("activity_fqdzz_no_alliance"),G_t4,CCSizeMake(300,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            noCellLb:setPosition(CCPointMake(cellWidth/2,tvHeight/2))
            layerBg:addChild(noCellLb,2)
        end
    end
    tabMenu:setPosition(ccp(0,0))
    tabMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    self.contentBg:addChild(tabMenu,1)
end

function warDirectorChallengeRewardSD:tick()
    if warDirectorVoApi:checkWeekNeedReset()==true then
        local function initCallBack()
            self:initContent()
        end
        warDirectorVoApi:requestInitChallengeData(initCallBack)
    end
end

function warDirectorChallengeRewardSD:dispose()

    base:removeFromNeedRefresh(self)

    self.dialogHeight=nil
    self.dialogWidth=nil

    self = nil
end

